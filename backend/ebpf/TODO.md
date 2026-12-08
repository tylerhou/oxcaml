# eBPF backend: TODO

Known problems with the current minimal implementation, and unsupported
features. The minimal implementations were chosen only to stop the compiler
crashing on `tests/count_exec.ml`; most are not correct in general. A fuller
(but also unfinished) implementation of `proc.ml`, `cfg_selection.ml` and
`emit.ml` is on the `ebpf-nonmechanical` branch, with its rationale in
`DECISIONS_NONMECHANICAL.md`.

## Priorities

Ranked by what most limits real, loadable eBPF programs. Items near the top
block the ones below them or silently produce wrong code. The sections after
this one have the details.

1. **Loadable output.** libbpf can now open both tests' objects (with
   `-freestanding`, `[@ebpf.program]` and `[@@@ebpf.license]`). Left:
   - the Merlin import for the attributes and `-freestanding`;
   - program symbols are mangled, and libbpf uses them as program names (the
     kernel truncates them to 15 characters: `camlCount_exec_`);
   - `[@@static]` submodule blocks (`Pmakeblock_2` in `count_exec`) are
     still emitted, giving an extra `.data` map with a relocation;
   - loading and running need CAP_BPF, so `runtest-ebpf` only runs the
     programs if `oxcaml-ebpf-run` is installed (`tests/ebpf_run.c`);
     otherwise those rules are skipped.

   See `LIBBPF_PLAN.md`; `tests/*.libbpf.diff.expected` and
   `tests/*.run.diff.expected` track progress.
2. **Maps** (BTF map definitions in a `.maps` section, pointer arguments to
   helpers, which take pointers to keys and values on the stack: needs the
   address of a stack slot, `r1 = r10; r1 += -n`, for a value that is not a
   spill). Maps are how programs share data with user space and keep state
   per key, beyond `[@@static]` globals.
3. **The rest of the integer instructions**: `-`, `&`, `|`, `^`, shifts,
   division and modulo; two-address constraints in selection (the emit
   workaround is only correct for commutative operations); 32-bit
   immediates; the 16-bit offset range check.
4. **Smaller loads and stores** (`u8`/`u16`/`u32`, sign extension). The
   program context and packet data are mostly 32-bit or smaller fields.
5. **`operation_supported` and `expression_supported`**, so unsupported OCaml
   features (floats, allocation, atomics, ...) give a clear error during
   selection instead of a "not implemented" crash or a failure in emit.
6. **OCaml-to-OCaml calls** (BPF-to-BPF: `loc_arguments`,
   `loc_results_call`, `call` to a local function). Flambda's `-O3`
   inlining covers many cases until then.
7. **32-bit helper results** (zero- and sign-extension), e.g.
   `bpf_get_prandom_u32`.
8. **Proper target description** (a `BPF` architecture in `Target_system`,
    `Config.architecture = "ebpf"`), for the arm64-flavored directives,
    symbol encoding and section flags. Not urgent while `llvm-mc` accepts the
    output.

Lower priority, or probably never supported: `Ibswap`, `Csel`, tail calls
(through program-array maps), exceptions, closures and indirect calls,
floats and vectors, atomics (these move up once maps work, for lock-free
counters).

## proc.ml

### Minimal implementations that are wrong in general
- Calls destroy r0-r5 (`destroyed_at_terminator`), leaving only r6-r9 for
  values live across a call; the rest are spilled.
- `destroyed_at_basic` returns `[||]`; correct while no basic instruction
  clobbers a register (no allocation, polling or division).
- The frame is only spill slots (`frame_size` is their total size; no
  return address, since BPF calls save it themselves). eBPF has no stack
  pointer to adjust: r10 is a read-only pointer to the top of a fixed
  512-byte stack, so the prologue and epilogue emit nothing. Slot offsets
  keep the shared meaning (bytes above a stack pointer at the bottom of the
  frame); emit addresses slot offset `n` as `r10 - (frame_size - n)`.
  The 512-byte limit is not checked: it applies to the combined stack of a
  BPF-to-BPF call chain (less with tail calls), which needs the whole
  call graph, and the verifier reports it at load time.
  `Ladjust_stack_offset` (dynamic stack offset) is unsupported.
- `precolored_regs` includes r10. r10 is not allocatable
  (`Regs.available_registers` excludes it), and IRC indexes
  `ok_colors.(Regs.index_in_class reg)` (`regalloc_irc.ml`), which is out of
  bounds for r10. Build the set from `Regs.available_registers Int64`.
- `types_are_compatible` is always `true`. Only correct while every value is
  an integer; floats and vectors should be rejected.
- `phys_reg` ignores the machine type, so a float or vector would silently get
  an integer register.
- `loc_parameters`, `loc_external_arguments` assign r1-r5, and more than 5
  arguments (or more than one result) is a `Misc.fatal_error` without a
  source location. BPF has no stack arguments, and clang also rejects such
  calls ("too many arguments"), but with a proper error. Report it as a
  located error once OCaml-to-OCaml calls are supported (`[@ebpf.program]`
  functions already must take exactly one argument). Dummy external
  arguments get a register instead of `[||]`. Only integer external
  arguments are possible in eBPF.
- `assemble_file` returns `0` without assembling, so no object file is
  produced. It should run a BPF assembler (`llvm-mc -triple bpfel
  -filetype=obj`, or `clang -target bpf -c`), which needs `configure` support
  (`Config.asm` is the host assembler).

### Still stubs (fail with "not implemented")
- `loc_arguments`, `loc_results_call` (any non-inlined OCaml call).
- `destroyed_at_raise` (exceptions).
- `has_three_operand_float_ops` (floats; should be `false`).
- `operation_supported`, `expression_supported`. These must say which Cmm
  operations eBPF supports (no floats, vectors, allocation, atomics, `clz`,
  `ctz`, `popcnt`, 128-bit ops, `mulhi`, probes, polling, TLS/DLS), or
  unsupported ones reach emit and fail there.
- `set_pending_jit_run`, `clear_pending_jit_run` (no JIT; should be no-ops).

### Placeholders
- `loc_exn_bucket = Reg.dummy`, `trap_frame_size_in_bytes = 0`,
  `max_arguments_for_tailcalls = 0`, `stack_ptr_dwarf_register_number = 0`
  (should be 10), `domainstate_ptr_dwarf_register_number = 0` (no domain
  state).

## cfg_selection.ml

- `pseudoregs_for_operation` is a stub and `insert_op_debug` is `Use_default`,
  so there are no two-address constraints. eBPF ALU instructions are all
  `dst op= src`. Emit currently handles the three-address forms itself (see
  below), which is incomplete.
- `is_immediate` only accepts 32-bit immediates for comparisons (`Icomp`,
  and conditional branches through the default `is_immediate_test`). Other
  operations load constants into registers (`r3 = 3; r0 *= r3`) instead of
  using 32-bit immediates (`r0 *= 3`).
- `is_store_out_of_range`, `is_offset_out_of_range` are always `Within_range`.
  eBPF memory offsets are signed 16-bit; larger offsets would be emitted and
  rejected by the assembler.
- `select_operation` is `Use_default`, so `Cbswap` is not selected as
  `Ibswap` (the shared selector fails on `Cbswap`).
- `select_addressing` never folds a constant offset into the addressing mode
  (`Iindexed 0` always), costing an extra add for field accesses.

## emit.ml

- Supported: integer and symbol constants, 64-bit loads/stores (`Word_int`,
  `Word_val`), `+` and `*`, moves, external calls (`call <name>`), `exit`,
  labels, `goto`, conditional branches (`Lcondbranch`, `Lcondbranch3`) and
  switches (as a chain of `if r == j goto`, since eBPF has no indirect
  jumps), comparisons as values (`Icomp`, as `if a op b goto set; rD = 0;
  goto done; set: rD = 1; done:`, correct even when `rD` is an operand),
  and `<<=`/`s>>=` by an immediate (to tag and untag `int`s).
  `Ieventest` has no single eBPF instruction (only `JSET`, jump if bits
  set), so it is `if r & 1 goto skip; goto L; skip:`. `Lcondbranch3` is an
  unsigned comparison with 1, as on amd64.
  Everything else fails with "eBPF: this instruction is unsupported": other
  ALU operations, OCaml calls
  and tail calls, sub-word loads/stores (`u8`/`u16`/`u32`, sign extension),
  `Ibswap`, `Csel`.
- The `unit` argument of a helper with no arguments is still passed
  (`r1 = 1`).
- External calls to names that are not BPF helpers (kfuncs, BPF-to-BPF calls
  to C functions) fail with "unsupported".
- Helpers returning 32-bit values (e.g. `bpf_get_prandom_u32`, `__u32`) need
  a 32-bit OCaml result type and zero- or sign-extension, as clang does
  (`r0 <<= 32; r0 >>= 32`, or `r0 = w0` with `-mcpu=v3`). Neither is
  supported yet; declaring such a helper as returning `int64` trusts the
  upper 32 bits of `r0`.
- Three-address ALU forms are emitted as `rD = rA; rD op= rB`, or
  `rD op= rA` when `rD` is `rB`. The second is only correct for commutative
  operations; non-commutative ones (sub, div, shifts) will need
  `pseudoregs_for_operation` or a scratch register.
- `Const_int` is always printed as `rD = n`. Constants outside 32 bits need
  the `rD = n ll` (64-bit load) form.
- Only moves, spills and reloads use stack slots
  (`regalloc_stack_operands.ml` allows no other stack operands); a move
  between two stack slots is unsupported.
- `end_assembly` emits nothing: no frame tables or other runtime data.
- Function names are OCaml-mangled (`camlCount_exec__count_exec_2_5_code`).
  There is no way to name the entry point or put it in a program section
  (e.g. `SEC("tracepoint/syscalls/sys_enter_execve")`), and no `license`
  section. libbpf needs both to load a program.

## Shared code issues

- `Config.architecture` and `Target_system.architecture ()` still describe the
  host (arm64), so the shared directive printer makes arm64 choices:
  `.type sym,%function` instead of `@function`, arm64 symbol encoding and
  section flags. `llvm-mc` accepts these today. Alignment was the one that
  broke (`.align 3` is a byte count for BPF); `Emit.begin_assembly` now
  prints `Align` itself as `.p2align`. A real fix is a `BPF` architecture in
  `Target_system` plus `Config.architecture = "ebpf"` in the eBPF build.
- The data emitted for every OCaml module (module block, closures,
  `gc_roots`, `caml_curry*` references) is useless on eBPF, and references to
  code addresses from `.data` are likely to be rejected by libbpf.
- Global symbol names contain `$` (e.g. `camlCount_exec__$2b_0_3`).

## Language / runtime features

- Tagged integers: an OCaml `int` is stored as `2n+1`, so a program's return
  value and any `int` stored in a map are off. `count_exec` returns `r0 = 1`
  for `0`. Return values should be `int64_u` (or similar).
- Allocation (`Calloc`): eBPF has no heap or GC. Module initialization that
  allocates (e.g. top-level `ref`s outside a `[@@static]` module) cannot run.
- Exceptions (raise, try): no unwinding; needs a lowering or must be rejected.
- Closures and indirect calls: eBPF has no indirect calls.
- Tail calls to other functions: eBPF has no general tail call; `call; exit`
  grows the stack and hits the verifier's 8-frame limit. BPF tail calls go
  through a program-array map.
- Floats, vectors, atomics: not supported.
- Stack checks are off (`Config.no_stack_checks`), so `Cfg_stack_checks`
  only inserts `Lstackcheck` in frames of at least
  `Domainstate.stack_guard_stride` (4096) bytes. Emit does not support it,
  so such a frame fails with "this instruction is unsupported" instead of a
  frame-size error; the verifier would reject it anyway (over 512 bytes).
- Module initialization code (`caml..._entry`) is emitted but has no meaning
  in an eBPF program.

## `[@@static]` modules (see `OXCAML_CHANGES.md`)

- Merlin has not been updated for the `parsing/builtin_attributes.ml` change;
  the Merlin CI check will fail until `import-ocaml-source.sh` is run.
- Functions are rejected in `[@@static]` modules (only constants and record
  literals are allowed). Easy change if wanted, to keep accessors next to
  their state: also accept `Texp_function` in `register_static_module`;
  functions never hold heap state.
- Mutable mixed records are rejected if they have any value field, even an
  immediate one: `{ mutable hits : int; mutable sum : int64# }` fails with
  "a mutable field may hold a pointer". Flambda's `Block_kind.Mixed` only
  has the shape, whose value-prefix kinds lack subkinds, so
  `static_storage_block` can't tell `int` from a pointer. Needs the
  subkinds threaded through `Block_kind.Mixed`, or the check done earlier,
  on Lambda's mixed block shape.
- Each static block keeps its 8-byte OCaml header, visible in a libbpf map.
- All-zero modules could go in `.bss.<name>`; they always use `.data.<name>`.
- Section names are only `.data.` plus the module's own name, lowercased:
  `A.S` and `B.S` share `.data.s`, and characters such as `'` are not
  escaped.
- After a `Csection`, a local symbol's definition label is tagged with the
  custom section, but references to it (`emitaux.ml` `Csymbol_address` /
  `Csymbol_offset`, arm64 `emit.ml` and `dsl_helpers.ml`) still use `Data`.
  Static-storage symbols are global today, so this doesn't arise yet; it would
  break label resolution in the binary emitter/JIT.
- Rejected with an error with `-llvm-backend` and for macOS and MASM
  assemblers, which need their own section syntax.

## `-freestanding`

- Other units can still refer to a freestanding unit's omitted symbols
  (`camlA`, closures, `entry`, `gc_roots`) through its `.cmx`, and fail at
  link time. Record freestanding in the `.cmx` and reject such imports, or
  stop exporting the omitted symbols.
- The reference check walks Cmm with `Cmm.iter_shallow`, which skips the
  defining expression of `Cphantom_let`. Flambda 2's `to_cmm` does not
  produce phantom lets today; walk them if it starts to.
- With `-Oclassic`, every unit fails the reference check: classic mode emits
  an extra unreferenced local block pointing at each closure, which
  Simplify deletes at `-O2`/`-O3`. The same kind of leftover is the
  `[@@static]` submodule block (`Pmakeblock_2` in `count_exec`), which is
  still emitted.
- Errors are `Misc.fatal_error`s without source locations.
- Merlin does not know the flag.

## Testing

- Run with
  `ARCH=ebpf dune build --build-dir=_build_ebpf @backend/ebpf/tests/runtest-ebpf`
  (add `--auto-promote` to update golden files). It rebuilds
  `boot_ocamlopt.exe` for eBPF as needed. It is not part of `make test`.
- Tests: `count_exec` (static counters), `external_call` (one helper call),
  `wide_const` (64-bit constants need `ll`), `live_across_call` (values live
  across a helper call must be in r6-r9), `spill_across_call` (6 values
  live across a helper call: 4 in r6-r9, 2 spilled), `spill_pressure` (12
  values live at once, no call), `branches` (every branch form
  reachable from OCaml: each `if` or `match` arm adds its own bit to one of
  three result words, so the run diff compares clang's and our branch
  outcomes). `Itruetest`/`Ifalsetest` are not covered: a `bool` test
  compiles to a comparison with 1, and no other source was found.
  `comparisons` (the same 60 comparisons as `branches`, used as values and
  summed into result words; also a `bool` stored and reloaded through a
  static field, and a standalone `let ( < )`).
- Each test is a `.ml`/`.c` pair compiled with `-O3 -freestanding`, with
  checks, shown for `count_exec`:
  - `count_exec.s.expected`: our full assembly.
  - `count_exec.body.diff.expected`: clang's function body against ours
    (`body.sh` extracts it and strips OCaml mangling).
  - `count_exec.llvm-mc.expected`: `llvm-mc -triple bpfel` errors.
  - `count_exec.libbpf.diff.expected`: what libbpf sees in each object
    (`libbpf.sh`: sections, symbols, license, maps and programs).
  - `count_exec.run.diff.expected`: both objects loaded through the kernel
    verifier and run 5 times with `BPF_PROG_TEST_RUN`; return value and
    data maps as 64-bit words. Needs `oxcaml-ebpf-run` (`tests/ebpf_run.c`,
    install command in its header) on the PATH with CAP_BPF, otherwise
    skipped. It is installed on the main dev machine.
- The dune rules are generated: add a test to the `tests` list in
  `tests/gen/gen_dune.ml` (with `--nonzero-retval` if its return value
  varies), create empty `*.expected` files, and run with `--auto-promote`
  until stable (the first run only updates `dune.inc`).
- `*.clang.s` were generated with clang 18:
  `clang -O2 -target bpf -fno-verbose-asm -I/usr/include/aarch64-linux-gnu
  -S <test>.c`. Test programs use `SEC("syscall")`, which is test-runnable
  without input (`bpftool prog run` can't run it: it always passes
  `data_in`).
- Error cases (rejected attributes, too many arguments) have no automated
  tests: the generator only handles successful compiles.
- Not documented yet: the minimal `proc.ml`, `cfg_selection.ml` and `emit.ml`
  implementations are not described in a `DECISIONS` file.

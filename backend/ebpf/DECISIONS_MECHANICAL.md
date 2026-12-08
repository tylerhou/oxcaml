# eBPF backend: decisions (mechanical files)

Each entry documents a function or type added while making
`ARCH=ebpf dune build --build-dir=_build_ebpf boot_ocamlopt.exe` compile, in
the order the compile errors were fixed.

See `DECISIONS_NONMECHANICAL.md` for `cfg_selection.ml`, `proc.ml` and the
full `emit.ml`.

## arch.mli / arch.ml

### `arch.mli`
amd64 and arm64 have an `arch.mli`, so eBPF does too. The signatures are
copied from `arm64/arch.mli`.

### `type bswap_bitwidth = Sixteen | Thirtytwo | Sixtyfour`
Operand width of a byte swap, mirroring `Cmm.bswap_bitwidth` (as on
amd64/arm64, so `Arch` does not depend on `Cmm`).

### `type specific_operation = Ibswap of { bitwidth : bswap_bitwidth }`
eBPF's only specific operation: `BPF_END` (`be16`/`be32`/`be64`, and
`bswap16/32/64` in ISA v4), a one-address byte swap `dst = bswap(dst)`.
`Operation.t` has no generic byte swap: `Cbswap` must be selected by each
backend (the shared selector fails on it). Without this, `Cmm_helpers.bbswap`
falls back to calling `caml_bswap*` C functions, which don't exist in eBPF.
Network packet fields are big-endian, so eBPF programs need this a lot.

History: the type was first empty (`|`), but about 47 shared `Specific _`
cases then fail with warning 56 (unreachable-case), and
`backend/llvm/llvmize.ml` names `Arch.Ibswap` directly. So the type has the
one real constructor that eBPF needs.

### `int_of_bswap_bitwidth : bswap_bitwidth -> int`
Helper for equality and printing (16/32/64), as on arm64.

### `equal_specific_operation : specific_operation -> specific_operation -> bool`
Required by `Operation`. Compares the bit widths.

### `operation_is_pure : specific_operation -> bool`
Required by `Operation.is_pure`. A byte swap is pure.

### `specific_operation_name : specific_operation -> string`
Required by `Operation`. `"bswap"`, as on arm64.

### `print_specific_operation`
Required by `Printoperation`. Prints `bswap<width> <reg>`, as on arm64.

### `strength_reduce_mul : int -> specific_operation option`
Used by the peephole optimizer. Always `None`: a byte swap can't replace a
multiplication.

### `fold_delta_into_specific_operation`
Used by the peephole optimizer. Always `None`: a byte swap can't absorb an
added constant.

### `llvm_intrinsic_name : specific_operation -> string option`
New shared `Arch` function (also added to amd64 and arm64). `llvmize.ml`
used to match `Arch.Illvm_intrinsic` directly, which forced every backend to
have that constructor even though it only exists for `-llvm-backend`. It now
asks `Arch.llvm_intrinsic_name` instead. amd64/arm64 return the name carried
by `Illvm_intrinsic`. eBPF has no such constructor and always returns `None`.
The remaining `Ibswap` match in `llvmize.ml` disables `redundant-case`,
because the wildcard after `Ibswap` is redundant on eBPF.

### `equal_addressing_mode : addressing_mode -> addressing_mode -> bool`
Required by `Operation`. Compares the `Iindexed` displacements.

### `division_crashes_on_overflow = false`
Used by `Cmm_helpers`. eBPF division never traps: division by zero gives 0,
modulo by zero leaves the dividend unchanged, and `min_int / -1` does not
fault.

### `allow_unaligned_access = false`
Used by `Cmm_helpers`. The verifier rejects misaligned pointer accesses for
many program types (and always under strict alignment), so the compiler must
not assume unaligned loads/stores are allowed.

### `frame_hot_regs = [||]`
Used by `Emitaux` to encode short GC frame descriptors. eBPF has no OCaml
runtime or GC, so no registers are marked hot. Frame descriptors with live
registers just use the long encoding. Must be revisited if a runtime is ever
added: it has to match `caml_frame_hot_regs` in
`runtime/caml/frame_descriptors.h`.

### `addressing_displacement_for_llvmize : addressing_mode -> int`
Required by `backend/llvm/llvmize.ml`. Returns the `Iindexed` displacement.
Only used with `-llvm-backend`.

### `operation_allocates : specific_operation -> bool`
Used by the zero-alloc checker. A byte swap does not allocate.

### `equal_addressing_mode_without_displ : addressing_mode -> addressing_mode -> bool`
Used by the vectorizer. Every eBPF address is one base register plus a
displacement, so any two `Iindexed` modes are equal ignoring the displacement.

### `isomorphic_specific_operation : specific_operation -> specific_operation -> bool`
Used by the vectorizer. Same as `equal_specific_operation`, as on arm64:
`Ibswap` has no addressing mode or displacement to ignore.

### `addressing_offset_in_bytes`
Used by the vectorizer to decide whether two memory accesses are adjacent.
Always `None` (unknown), as on arm64: eBPF has no vector instructions, so
there is nothing to gain. amd64's `Iindexed` case could be copied if needed.

### `offset_addressing : addressing_mode -> int -> addressing_mode`
Used by the shared selector (e.g. `emit_stores`). Adds the delta to the
displacement, with no range check (as on amd64).

### `identity_addressing = Iindexed 0`
The base register itself, with no displacement.

### `num_args_addressing : addressing_mode -> int`
`Iindexed` uses one register argument (the base).

## CSE.ml

### `Specific (Ibswap _) -> Class Op_pure`
A byte swap is pure, so CSE may reuse its result (as on arm64).

## vectorize_specific.ml

### `memory_access : Arch.specific_operation -> Memory_access.t option`
`None`: a byte swap doesn't access memory.

### `is_seed_store : Arch.specific_operation -> _ option`
`None`: a byte swap is not a store, so it can't seed a vectorization group.

## simd_selection.ml

### `vector_width_in_bits = 0`
eBPF has no vector registers. The vectorizer only forms a group when
`vector_width_in_bits / access_width > 1`, so `0` means it never does (and its
group-size assertion is never reached).

### `vectorize_operation`
Always `None` (never vectorize), same as arm64's stub.

## stack_check.ml

### `stack_threshold_size = Config.stack_threshold * 8`
Same as amd64/arm64. Only used by `Cfg_stack_checks` to decide which frames
need a runtime stack check, which only matters if stack checks are enabled.

### `linear : Linear.fundecl -> Linear.fundecl`
The identity: no `Lstackcheck` is inserted. eBPF programs have no OCaml
runtime stack to grow (no domain state, no fibers). The kernel provides a
fixed stack and the verifier enforces its size limit (512 bytes per frame) at
load time. If the CFG stack-check pass (`-cfg-stack-checks`) still inserts
`Stack_check`, emit must reject it.

## regalloc_stack_operands.ml

### `basic`, `terminator`
Both always return `May_still_have_spilled_registers`, i.e. never rewrite a
spilled register into a stack operand. No eBPF ALU or jump instruction takes
a memory operand (only `LDX`/`ST`/`STX` touch memory), so every spilled value
must be reloaded into a register. arm64 only rewrites its sub-word moves and
probe terminators, neither of which eBPF has.

## emit.ml (stubs)

### `fundecl`, `data`, `begin_assembly`, `end_assembly`
Required by `emit.mli`. All do nothing, so no assembly is produced yet.

### `register_expect_asm_callback`, `expect_asm_whole_function`
Required by `emit.mli`; only used by `%%expect_asm` tests. A no-op and
`ref false`, as on arm64.

## proc.ml, cfg_selection.ml (stubs)

Every function calls `not_implemented`, which fails with
"eBPF: <Module>.<function> is not implemented". Values that are read when
the compiler starts get placeholders: `loc_exn_bucket = Reg.dummy`, `0` for
the integers and `[||]` for the register arrays. `type slot_offset` is copied
from `proc.mli`. The `cfg_selection.ml` stubs have type annotations because
shared code relies on their result types to resolve constructors such as
`Constrained` and `Within_range`. The real implementations are on the
`ebpf-nonmechanical` branch.

## Helper ids (`backend/ebpf_helpers.ml`)

- External calls whose native name is a BPF helper (`bpf_` plus the name in
  `___BPF_FUNC_MAPPER`) are emitted as `call N`, as clang does. libbpf treats
  a call to an undefined name as a kernel extern (kfunc) and needs BTF for it.
- `backend/ebpf_helpers.ml` is generated by `gen_helpers.sh` from
  `linux/bpf.h` and checked in, so the build doesn't depend on kernel headers.
  The current table comes from Linux 6.8 (`linux-libc-dev` 6.8.0-151,
  helpers 1-211). Helper ids are stable uAPI, so new kernels only add
  entries; rerun the script to pick them up.
- The root `dune` lists the backend's modules explicitly and every arch must
  provide the same set, so the table lives in the shared `backend/` directory
  rather than in `backend/ebpf/`.
- Other external names fail with "unsupported" until kfuncs or BPF-to-BPF
  calls are supported.

## Program sections and license (`emit.ml`)

- A function with `[@ebpf.program "section"]` (`Linear.fundecl.
  fun_ebpf_program`) goes in that section, flagged `"ax"`. Other functions
  go in `.text`, where libbpf treats them as BPF-to-BPF subprograms.
  `-function-sections` is ignored: libbpf would list each `.text.<name>`
  section as a program.
- Switching to a named code section uses the same
  `unsafe_set_internal_section_ref Text` workaround as arm64.
- `[@@@ebpf.license "..."]` (`Lambda.ebpf_license`) is emitted at the end of
  the unit as a `license` section holding the NUL-terminated string, with no
  symbol: libbpf only reads the section.

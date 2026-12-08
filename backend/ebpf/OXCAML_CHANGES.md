# Changes to OxCaml outside the eBPF backend

Changes to shared compiler code (front end, Lambda, Flambda 2, Cmm, emission)
made for the eBPF backend. The backend's own files are covered by
`DECISIONS_MECHANICAL.md` and `DECISIONS_NONMECHANICAL.md`.

## `[@@static]` modules: statically allocated storage

### Decision
A module binding annotated with `[@@static]` has its values allocated
statically, with no initialization code, in a data section named after the
module:

```ocaml
type counter = { mutable v : int64_u }

module Counters = struct
  let exec_count = { v = #0L }
  let weighted = { v = #0L }
end [@@static]

let count_exec _ctx =
  let n = Counters.exec_count.v + #1L in
  Counters.exec_count.v <- n;
  ...
```

Reads and writes stay ordinary field accesses. Each mutable block becomes a
data symbol in section `.data.<module name, lowercased>` (`.data.counters`
here), and code refers to it directly by symbol:
`r1 = camlM__exec_count_0 ll`, then `*(u64 *)(r1 + 0)`. That is the code clang
generates for a C global.

### Why
eBPF programs keep state in global variables. libbpf turns each data section
of the object file (`.data`, `.bss`, `.rodata`, `.data.<name>`, ...) into an
array map that user space can read and write. Without this change, module-level
mutable values (`ref`s, mutable records) are allocated by the module's
initialization code, which eBPF can't run (there is no OCaml heap or
allocator), and functions reach them through slots in their closures.

Alternatives considered:
- New syntax (`[%bpf_get x]`, `let%bpf_global`): reads and writes would no
  longer look like normal OCaml.
- Top-level `let mutable`: the nicest syntax, but OxCaml only allows
  `let mutable` for local variables (`typemod.ml` always type-checks top-level
  bindings as `Immutable`), so this changes the type checker.
- Statically allocating every suitable top-level mutable block automatically,
  with no annotation: no way to report an error when a value can't be made
  static, and no per-module section.

### Semantics
- Only a structure can be annotated. `[@@static]` on a functor, functor
  application, alias or unpacked module is an error.
- Each value bound directly in the structure (`let x = ...`) must be a
  constant (`10`, `"s"`, `true`, `None`) or a record literal, checked
  syntactically in `Translmod`; anything else (arrays, functions, values
  computed by `if` or a call) fails with "Only constants and records can be
  bound in a [@@static] module."
- Each mutable block among them must be statically allocatable, or
  compilation fails with "This value cannot be statically allocated: ...":
  - its initial field values must be compile-time constants;
  - it must be at toplevel, so not inside a functor body;
  - it must not be stack-allocated;
  - none of its fields may hold a pointer. Value fields must have immediate
    types (`int`, `bool`, constant-only variants); unboxed fields (`int64_u`,
    ...) are fine. Float records are not supported.
- The pointer restriction keeps static storage safe on every target, not just
  eBPF. A statically allocated block is never scanned by the GC, so a heap
  pointer stored in it would go stale.
- Constants and immutable records are compiled as before. Flambda 2 already
  allocates them statically, in `.data`, not in the module's section.
- Native code with Flambda 2 only. In bytecode the attribute is only checked
  to be on a structure.
- Sections are named for ELF assemblers (`"aw",@progbits`). With
  `-llvm-backend`, or when the assembler is macOS's or MASM, the attribute is
  rejected with an error in `Translmod`.

### Implementation

1. **Front end** (`parsing/builtin_attributes.ml{,i}`): `"static"` is added to
   `builtin_attrs`, so a misplaced `[@@static]` gets warning 53, and
   `has_static` reads it. This is a front-end change, so Merlin must be
   updated.

2. **Lambda** (`lambda/lambda.ml{,i}`, `lambda/translmod.ml{,i}`):
   - New `Lambda.Static_storage`: a table from `Ident.t` to the section name and
     location of the binding, and a table from data symbol names to section
     names. It is global state, reset by `Translmod.transl_implementation`.
     Threading it through `Lambda.program`, Flambda 2's environment and
     `Flambda_unit` would touch many more files.
   - `Translmod.transl_structure`: for a `Tstr_module` with `[@@static]`,
     `register_static_module` records every identifier bound by a `Tstr_value`
     in the structure. New error `Static_module_not_a_structure`.

3. **Flambda 2** (`middle_end/flambda2/from_lambda/closure_conversion.ml`):
   `close_let` gets a case for `Make_block (_, Mutable, _)` bound to a recorded
   identifier. `static_storage_block` checks the conditions above (user errors
   via `Location.raise_errorf`) and builds `Static_const.block ... Mutable ...`.
   That constructor already existed but was never produced. The block is
   registered with `register_const0` (mutable constants are never shared), its
   symbol is recorded in `Static_storage` with its section, and its
   approximation is `Unknown` so loads from it are never constant-folded.

4. **Cmm and emission**:
   - New data item `Cmm.Csection of string`: the following data items go in
     the named section.
   - `To_cmm_static.static_const0` used to reject every mutable static block
     ("the GC does not currently support mutable fields"). It now accepts one
     whose symbol is recorded in `Static_storage` and puts `Csection` before
     it. `To_cmm_static` emits each static constant as its own `Cdata`
     phrase, and every backend's `Emit.data` starts with `D.data ()`, so the
     section only applies to that block.
   - `Emitaux.emit_data_item`: `Csection` switches section with
     `D.switch_to_section_raw` and aligns to `Arch.size_addr`. `Cdefine_symbol`
     now defines its label in the current section instead of always `Data`,
     because `Asm_directives.define_label` checks the label's section. New
     `Asm_directives.current_section` for this.
   - `Printcmm` prints `Csection`; `To_cmm_result.defines_a_symbol` treats it as
     not defining a symbol; `Llvmize` fails on it.

### Testing
- `testsuite/tests/flambda2/static_module.ml` (native): an int field, an
  `int64_u` field and a constant-constructor field in a `[@@static]` module,
  updated 100 times with allocation and `Gc.full_major` in between. Their data
  is in `.data.storage`.
- By hand, on eBPF and arm64: each error message above, and that the counter
  program compiles to direct symbol loads and stores with module
  initialization reduced to `r0 = 1; exit`.

### Known gaps
- Each block keeps its 8-byte OCaml header, so a libbpf map dump shows it.
- An all-zero module could go in `.bss.<name>`; it always uses `.data.<name>`.
- Module names are not escaped or truncated for the section name. libbpf map
  names derived from long section names may be truncated.

## `-freestanding`: no OCaml-only data

### Decision
With `-freestanding`, a unit is compiled without the pieces only the OCaml
runtime uses: the module block, static closure blocks (including ones To_cmm
lifts itself), the `gc_roots` table, the module initialisation function
(`entry`) and the table of external primitive references. Function code and
other static data are emitted as usual.

### Why
eBPF has no runtime to run module initialisation or scan GC roots, and libbpf
rejects the leftovers: closures reference `caml_curry*` (an undefined extern),
the primitive table references helpers by name, and relocations inside
`.data` are ignored. Not generating them is simpler and more predictable than
filtering the output afterwards (option 2b in `LIBBPF_PLAN.md`).

### Semantics
- Module initialisation must not run any code (its Cmm body must just return
  symbols). Otherwise: "-freestanding: module initialisation must not run any
  code". Values must therefore be static, e.g. via `[@@static]`.
- No emitted function or data item may refer to an omitted symbol, so
  functions cannot be used as values. Otherwise: "-freestanding: X refers to
  Y, which is a module block or closure and is not emitted".
- Not specific to eBPF; on native targets the result is not a runnable OCaml
  unit, only code and data.

### Implementation
- `driver/oxcaml_flags.ml{,i}`, `driver/oxcaml_args.ml{,i}`: the flag.
- `to_cmm_static.ml`: the module block and static closure blocks are recorded
  as omitted (`To_cmm_result.omit_symbols`) instead of emitted.
  `to_cmm_set_of_closures.ml` does the same for closures lifted by To_cmm.
- `to_cmm.ml`: no `gc_roots` or `entry`; checks the initialisation body, then
  walks every emitted function and data item for references to omitted
  symbols. The walk is on Cmm because Flambda's free names over-approximate:
  a direct call still names the callee's closure.
- `asmgen.ml`: skips the external primitive reference table.

### Known gaps
See the `-freestanding` section of `TODO.md`.

## `[@ebpf.program]` and `[@@@ebpf.license]` attributes

### Decision
```ocaml
let[@ebpf.program "syscall"] count_exec _ctx =
  ...
  #0L

[@@@ebpf.license "GPL"]
```
`[@ebpf.program "section"]` marks a function as a BPF program entry point,
placed in the given ELF section (C's `SEC("...")`, from which libbpf derives
the program type and attach point). `[@@@ebpf.license "..."]` gives the
unit's license, emitted as libbpf's `license` section.

### Why
- Named for what they mean (a program, a license) rather than the mechanism
  (a section), so the compiler can also use them: non-program functions stay
  in `.text` as BPF-to-BPF subprograms, and later the program symbol could be
  unmangled or its signature checked.
- `ebpf.` namespaced, since the meaning is libbpf's.
- Threaded through the compiler like `[@cold]` rather than through a side
  table keyed by symbol: Simplify renames code ids (and so their symbols) as
  it rewrites functions, so only data carried in `Code_metadata` survives.
  Options compared in `LIBBPF_PLAN.md` (A, C, D).

### Semantics
- `[@ebpf.program]` takes a string literal; otherwise warning 47, and the
  attribute is ignored. Only the eBPF backend reads it.
- An `[@ebpf.program]` function must return an unboxed or untagged integer
  (`int64#`, `int32#`, ...); otherwise "An [@ebpf.program] function must
  return an unboxed or untagged integer." The kernel reads `r0` as a plain
  integer, so a tagged `int` would be off by the tag (`0` returns `1`) and a
  boxed value would return a pointer.
- An `[@ebpf.program]` function must take exactly one argument, the program
  context; otherwise "An [@ebpf.program] function must take exactly one
  argument, its context." The kernel passes only the context, in `r1`, so
  any other parameter would read garbage.
- `[@@@ebpf.license]` must be a top-level structure item with a string
  literal; otherwise "[@@@ebpf.license] takes a string literal, such as
  "GPL"." Only the eBPF backend reads it.
- Specialised or wrapper copies of a function made by the compiler do not
  inherit `[@ebpf.program]`.

### Implementation
- `parsing/builtin_attributes.ml`: both attributes are builtin.
- `lambda/lambda.ml{,i}`: `function_attribute.ebpf_program`, and
  `Lambda.ebpf_license`; `translattribute.ml` parses the function attribute,
  `translmod.ml` the floating one (and marks it used); `printlambda.ml`.
- Flambda 2: `Function_decl.ebpf_program` (`closure_conversion_aux`) into
  `Code_metadata.ebpf_program` (create, print, equality), kept by Simplify
  when it rebuilds code (`simplify_set_of_closures.ml`), `None` for
  compiler-generated code.
- `to_cmm_set_of_closures.ml`: `Cmm.Ebpf_program section` codegen option,
  converted to `Cfg.Ebpf_program` and then `Linear.fundecl.fun_ebpf_program`
  (`cfg_to_linear.ml`). Exhaustive matches updated in `printcmm.ml`,
  `zero_alloc_checker.ml`, `llvmize.ml` and `regalloc_rewrite.ml`.
- `backend/ebpf/emit.ml` puts the function in the section, and emits the
  license at the end of the unit.

### Known gaps
- Merlin has not been updated for the new attributes.
- Program symbols are still mangled.

# eBPF backend: plan for loading output with libbpf

Expands Priority 1 ("Loadable output") in `TODO.md`.

## Current state

Probing our `llvm-mc`-assembled output with `bpftool` (no root needed):

- `bpftool gen object` (static linking) refuses it: "failed to find BTF info
  for object". The linker requires BTF.
- `bpftool gen skeleton` (`bpf_object__open`) prints "skipping relo section
  .rel.data": relocations inside data sections are ignored, so OCaml blocks
  pointing at code are left unrelocated.
- Any symbolic call to an undefined symbol is treated as a kernel extern and
  needs BTF: "failed to find BTF for extern 'caml_curryI_I_RI'" and
  "... 'bpf_ktime_get_ns'". Helpers must be `call N`, and OCaml-only
  references must disappear.

The C objects (assembled from `tests/*.clang.s`, no BTF) open fine.

## What libbpf needs

1. Each program in an executable section whose name is a known `SEC()` type
   (e.g. `tracepoint/syscalls/sys_enter_execve`, `syscall`, `raw_tp/...`),
   with a global function symbol.
2. A `license` section holding a NUL-terminated string (e.g. `"GPL"`);
   GPL-only helpers need GPL.
3. Helpers called as `call N`. Symbolic calls only to BPF-to-BPF functions in
   the same object, or to kernel externs with BTF.
4. No undefined symbols other than real externs.
5. Global data in `.data`, `.bss`, `.rodata`, `.data.*` or `.bss.*`; these
   become array maps. Code-to-data relocations (`r1 = sym ll`) are supported;
   relocations inside data are not.
6. BTF is optional for open/load, but required for static linking, typed
   skeleton globals, CO-RE and kfuncs.

## 1. Entry points and license

| Option | How | Pros | Cons |
|---|---|---|---|
| A. Attribute `[@@ebpf.section "tracepoint/..."]` on a function | Thread through Lambda, Flambda and Cmm (`fun_codegen_options` or a new `Cfunction` field); emit `.section <name>,"ax"` | Source-level, beside the code, like C's `SEC()` | Most plumbing (Flambda function metadata); Merlin import |
| B. Module annotation `[@@ebpf.programs]` (like `[@@static]`) | Every top-level function in the module is a program; section from an attribute or naming convention | Reuses `[@@static]` machinery; also solves exports (section 2) | Still needs per-function section names; Merlin import |
| C. Flag `-ebpf-prog count_exec=tracepoint/...`, `-ebpf-license GPL` | Emit matches on the source-level function name | Smallest compiler change, no front-end work | Names outside the source; depends on name mangling; Merlin flag list |
| D. Post-process with `llvm-objcopy --rename-section` / `--add-section license=...` | Script or dune rule after assembling | No compiler change; works today for prototyping | Needs one section per function; brittle; mangled names |
| E. C shim: `SEC("...") int prog(void *ctx) { return ocaml_fn(ctx); }` plus `LICENSE`, statically linked | `bpftool gen object` / `bpf_linker` | License and sections in idiomatic C | Linker needs BTF from both objects (we have none); mangled names |

License options:

1. A flag, such as `-ebpf-license GPL`.
2. A floating attribute, `[@@@ebpf.license "GPL"]`.
3. `let license = "GPL" [@@section "license"]`. This needs header-less
   constant data, because an OCaml string has a header word.
4. objcopy, or the C shim.

Recommendation:

- Prototype with D.
- Then do A for programs, and license option 2. They are both attributes, so
  one Merlin import covers them.
- C is a cheap stepping stone if the front-end work should wait.

## 2. Removing OCaml-only data

What must go: the module block, closure blocks, `gc_roots`, `camlX__entry`,
the `caml_curry*` references from closures, and the table of external
primitive symbols that `asmgen.ml` adds to every unit (it still references
helpers such as `bpf_ktime_get_ns` by name).

| Option | How | Pros | Cons |
|---|---|---|---|
| a. Reachability filter in emit | Buffer `fundecl`s and data items until `end_assembly`; emit only what entry points reach via symbol references | Local to `backend/ebpf/emit.ml` | Needs entry points; must walk `Cmm` data items; drops module initialisation, so non-`[@@static]` toplevel state silently breaks |
| b. Freestanding mode in the middle end | `To_cmm` skips the module block, closures, `gc_roots` and `entry`; toplevel effects rejected | Clean by construction; right long-term shape | Touches shared Flambda 2 `to_cmm` |
| c. Strip after assembling (`llvm-objcopy`) | Remove symbols and sections | No compiler change | Doesn't work: OCaml and program data share `.data`/`.text` |
| d. Keep it | | Free | Already fails (see current state) |
| e. Restrict exports with an `.mli` | Export only entry points | Shrinks exports | Module block, `gc_roots` and `entry` remain |

Recommendation:

- Start with a, and make it an error if anything reachable references an
  undefined `caml*` symbol.
- Move to b once the set of allowed constructs is clear.

## 3. Testing against the C output

Each test has a `.c` and an `.ml` with the same program section, function and
license.

- **Level 1: structural, no root (dune, `runtest-ebpf`).**
  - Assemble both `.s` files to `.o`.
  - `tests/libbpf.sh` lists sections, global symbols, the license, and
    libbpf's view of the object: the maps and programs from
    `bpftool gen skeleton`, or libbpf's errors.
  - The C and OCaml listings are diffed, and the diff is a golden file
    `X.libbpf.diff.expected`.
- **Level 2: verifier, needs CAP_BPF.**
  - `bpftool prog loadall X.o /sys/fs/bpf/...` for both objects.
  - Record pass/fail and the verifier's instruction counts.
  - Manual or opt-in, because `sudo` needs a password here.
- **Level 3: behaviour, needs CAP_BPF.**
  - Use test-runnable program types (`syscall`, `raw_tp`, `xdp`; not
    tracepoint) with `BPF_PROG_TEST_RUN`.
  - Run both objects N times with the same input.
  - Compare return values and map contents, skipping the OCaml header word.
  - Tests may need a test-runnable `SEC` variant.
- **Level 4: userspace VM, no root (alternative to Level 3).**
  - ubpf or rbpf, with stubbed helpers.
  - Hermetic, but an extra dependency and no real verifier.

To verify early:

- Whether `.data.<name>` maps need BTF for usable skeletons. Open works
  without BTF, but typed fields need it.
- When to emit minimal `.BTF` and `.BTF.ext`, which static linking requires.

## Order

1. Level 1 harness (fails today, which is the point).
2. Helpers as `call N` (done).
3. Entry points and license via D (done; replaced by step 7).
4. Remove OCaml-only data (done with 2b instead of 2a: `-freestanding`, see
   `OXCAML_CHANGES.md`). Left in `count_exec`: the `Counters` submodule
   block (`Pmakeblock_2`, with a `.data` relocation).
5. Level 1 shows no libbpf errors (done for both tests). `count_exec` still
   has an extra `.data` map from `Pmakeblock_2`.
6. Level 2 and 3, by hand. Level 2 done (2026-12-07): the verifier accepts
   both tests' clang and OCaml objects (`bpftool prog loadall`, as root).
   The kernel truncates program names to 15 characters, so ours show as
   `camlCount_exec_` and `camlExternal_ca`. Level 3 done (2026-12-07): both
   tests use `SEC("syscall")`; a small libbpf runner (`bpftool prog run`
   always passes `data_in`, which syscall programs reject) ran each program
   5 times. `count_exec` gives the same counters (5 and 50) and return value
   (0) as C, and `external_call` returns a timestamp. The run found that a
   tagged `int` return gives 1 for 0, so `[@ebpf.program]` functions must now
   return an unboxed or untagged integer. Level 3 is now automated: the
   runner is `tests/ebpf_run.c`, installed once with CAP_BPF as
   `oxcaml-ebpf-run` (see its header). When it is on the PATH,
   `runtest-ebpf` runs both objects and diffs their output against
   `tests/*.run.diff.expected`. Level 2 is covered too, since running
   loads through the verifier.
7. Attributes (A) instead of D (done, except the Merlin import):
   `[@ebpf.program "section"]` on a function and `[@@@ebpf.license "..."]`,
   see `OXCAML_CHANGES.md`. Non-program functions stay in `.text` as
   BPF-to-BPF subprograms. Program symbols are still mangled
   (`camlCount_exec__count_exec_2_5_code`), and libbpf uses them as program
   names.

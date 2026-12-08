let tests =
  [ "count_exec", "";
    "external_call", "--nonzero-retval";
    "wide_const", "";
    "live_across_call", "";
    "branches", "";
    "comparisons", "";
    "spill_across_call", "";
    "spill_pressure", "" ]

let template =
  {|(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (targets ${name}.s)
 (deps ${name}.ml)
 (action
  (run
   %{dep:../../../boot_ocamlopt.exe}
   -nostdlib
   -nopervasives
   -O3
   -freestanding
   -S
   -c
   %{deps})))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (diff ${name}.s.expected ${name}.s)))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (progn
   (with-stdout-to
    ${name}.clang.body
    (run sh %{dep:body.sh} %{dep:${name}.clang.s} ${name}))
   (with-stdout-to
    ${name}.body
    (run
     sh
     %{dep:body.sh}
     %{dep:${name}.s}
     "caml${Name}__${name}_[0-9_]+_code"))
   (with-stdout-to
    ${name}.body.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      ${name}.clang.body
      ${name}.body)))
   (diff ${name}.body.diff.expected ${name}.body.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}))
 (alias runtest-ebpf)
 (action
  (progn
   (with-outputs-to
    ${name}.llvm-mc
    (with-accepted-exit-codes
     (or 0 1)
     (run
      llvm-mc
      -triple
      bpfel
      -filetype=obj
      %{dep:${name}.s}
      -o
      ${name}.o)))
   (diff ${name}.llvm-mc.expected ${name}.llvm-mc))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}
   %{bin-available:llvm-objdump}
   %{bin-available:llvm-readelf}
   %{bin-available:llvm-nm}
   %{bin-available:bpftool}))
 (alias runtest-ebpf)
 (action
  (progn
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:${name}.clang.s}
    -o
    ${name}.clang.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:${name}.s}
    -o
    ${name}.ml.o)
   (with-stdout-to
    ${name}.clang.libbpf
    (run sh %{dep:libbpf.sh} ${name}.clang.o))
   (with-stdout-to
    ${name}.libbpf
    (run sh %{dep:libbpf.sh} ${name}.ml.o))
   (with-stdout-to
    ${name}.libbpf.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      ${name}.clang.libbpf
      ${name}.libbpf)))
   (diff ${name}.libbpf.diff.expected ${name}.libbpf.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}
   %{bin-available:oxcaml-ebpf-run}))
 (alias runtest-ebpf)
 (action
  (progn
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:${name}.clang.s}
    -o
    ${name}.clang.run.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:${name}.s}
    -o
    ${name}.ml.run.o)
   (with-stdout-to
    ${name}.clang.run
    (run oxcaml-ebpf-run ${run_flags}${name}.clang.run.o 5))
   (with-stdout-to
    ${name}.run
    (run oxcaml-ebpf-run ${run_flags}${name}.ml.run.o 5))
   (with-stdout-to
    ${name}.run.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      ${name}.clang.run
      ${name}.run)))
   (diff ${name}.run.diff.expected ${name}.run.diff))))
|}

let () =
  List.iteri
    (fun i (name, run_flags) ->
      if i > 0 then print_newline ();
      let buf = Buffer.create 4096 in
      Buffer.add_substitute buf
        (function
          | "name" -> name
          | "Name" -> String.capitalize_ascii name
          | "run_flags" -> if run_flags = "" then "" else run_flags ^ " "
          | v -> invalid_arg ("gen_dune: unknown variable " ^ v))
        template;
      print_string (Buffer.contents buf))
    tests

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (targets count_exec.s)
 (deps count_exec.ml)
 (action
  (run
   %{dep:../../../boot_ocamlopt.exe}
   -nostdlib
   -nopervasives
   -O3
   -function-sections
   -freestanding
   -S
   -c
   %{deps})))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (diff count_exec.s.expected count_exec.s)))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (progn
   (with-stdout-to
    count_exec.clang.body
    (run sh %{dep:body.sh} %{dep:count_exec.clang.s} count_exec))
   (with-stdout-to
    count_exec.body
    (run
     sh
     %{dep:body.sh}
     %{dep:count_exec.s}
     "camlCount_exec__count_exec_[0-9_]+_code"))
   (with-stdout-to
    count_exec.body.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      count_exec.clang.body
      count_exec.body)))
   (diff count_exec.body.diff.expected count_exec.body.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}))
 (alias runtest-ebpf)
 (action
  (progn
   (with-outputs-to
    count_exec.llvm-mc
    (with-accepted-exit-codes
     (or 0 1)
     (run
      llvm-mc
      -triple
      bpfel
      -filetype=obj
      %{dep:count_exec.s}
      -o
      count_exec.o)))
   (diff count_exec.llvm-mc.expected count_exec.llvm-mc))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}
   %{bin-available:llvm-objcopy}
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
    %{dep:count_exec.clang.s}
    -o
    count_exec.clang.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:count_exec.s}
    -o
    count_exec.ml.o)
   (run
    sh
    %{dep:mark_program.sh}
    count_exec.ml.o
    count_exec.prog.o
    "camlCount_exec__count_exec_[0-9_]+_code"
    %{dep:count_exec.c})
   (with-stdout-to
    count_exec.clang.libbpf
    (run sh %{dep:libbpf.sh} count_exec.clang.o))
   (with-stdout-to
    count_exec.libbpf
    (run sh %{dep:libbpf.sh} count_exec.prog.o))
   (with-stdout-to
    count_exec.libbpf.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      count_exec.clang.libbpf
      count_exec.libbpf)))
   (diff count_exec.libbpf.diff.expected count_exec.libbpf.diff))))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (targets external_call.s)
 (deps external_call.ml)
 (action
  (run
   %{dep:../../../boot_ocamlopt.exe}
   -nostdlib
   -nopervasives
   -O3
   -function-sections
   -freestanding
   -S
   -c
   %{deps})))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (diff external_call.s.expected external_call.s)))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (progn
   (with-stdout-to
    external_call.clang.body
    (run sh %{dep:body.sh} %{dep:external_call.clang.s} external_call))
   (with-stdout-to
    external_call.body
    (run
     sh
     %{dep:body.sh}
     %{dep:external_call.s}
     "camlExternal_call__external_call_[0-9_]+_code"))
   (with-stdout-to
    external_call.body.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      external_call.clang.body
      external_call.body)))
   (diff external_call.body.diff.expected external_call.body.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}))
 (alias runtest-ebpf)
 (action
  (progn
   (with-outputs-to
    external_call.llvm-mc
    (with-accepted-exit-codes
     (or 0 1)
     (run
      llvm-mc
      -triple
      bpfel
      -filetype=obj
      %{dep:external_call.s}
      -o
      external_call.o)))
   (diff external_call.llvm-mc.expected external_call.llvm-mc))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}
   %{bin-available:llvm-objcopy}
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
    %{dep:external_call.clang.s}
    -o
    external_call.clang.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:external_call.s}
    -o
    external_call.ml.o)
   (run
    sh
    %{dep:mark_program.sh}
    external_call.ml.o
    external_call.prog.o
    "camlExternal_call__external_call_[0-9_]+_code"
    %{dep:external_call.c})
   (with-stdout-to
    external_call.clang.libbpf
    (run sh %{dep:libbpf.sh} external_call.clang.o))
   (with-stdout-to
    external_call.libbpf
    (run sh %{dep:libbpf.sh} external_call.prog.o))
   (with-stdout-to
    external_call.libbpf.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      external_call.clang.libbpf
      external_call.libbpf)))
   (diff external_call.libbpf.diff.expected external_call.libbpf.diff))))

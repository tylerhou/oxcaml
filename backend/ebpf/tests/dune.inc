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
   (with-stdout-to
    count_exec.clang.libbpf
    (run sh %{dep:libbpf.sh} count_exec.clang.o))
   (with-stdout-to
    count_exec.libbpf
    (run sh %{dep:libbpf.sh} count_exec.ml.o))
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
    %{dep:count_exec.clang.s}
    -o
    count_exec.clang.run.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:count_exec.s}
    -o
    count_exec.ml.run.o)
   (with-stdout-to
    count_exec.clang.run
    (run oxcaml-ebpf-run count_exec.clang.run.o 5))
   (with-stdout-to
    count_exec.run
    (run oxcaml-ebpf-run count_exec.ml.run.o 5))
   (with-stdout-to
    count_exec.run.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      count_exec.clang.run
      count_exec.run)))
   (diff count_exec.run.diff.expected count_exec.run.diff))))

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
   (with-stdout-to
    external_call.clang.libbpf
    (run sh %{dep:libbpf.sh} external_call.clang.o))
   (with-stdout-to
    external_call.libbpf
    (run sh %{dep:libbpf.sh} external_call.ml.o))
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
    %{dep:external_call.clang.s}
    -o
    external_call.clang.run.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:external_call.s}
    -o
    external_call.ml.run.o)
   (with-stdout-to
    external_call.clang.run
    (run oxcaml-ebpf-run --nonzero-retval external_call.clang.run.o 5))
   (with-stdout-to
    external_call.run
    (run oxcaml-ebpf-run --nonzero-retval external_call.ml.run.o 5))
   (with-stdout-to
    external_call.run.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      external_call.clang.run
      external_call.run)))
   (diff external_call.run.diff.expected external_call.run.diff))))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (targets wide_const.s)
 (deps wide_const.ml)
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
  (diff wide_const.s.expected wide_const.s)))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (progn
   (with-stdout-to
    wide_const.clang.body
    (run sh %{dep:body.sh} %{dep:wide_const.clang.s} wide_const))
   (with-stdout-to
    wide_const.body
    (run
     sh
     %{dep:body.sh}
     %{dep:wide_const.s}
     "camlWide_const__wide_const_[0-9_]+_code"))
   (with-stdout-to
    wide_const.body.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      wide_const.clang.body
      wide_const.body)))
   (diff wide_const.body.diff.expected wide_const.body.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}))
 (alias runtest-ebpf)
 (action
  (progn
   (with-outputs-to
    wide_const.llvm-mc
    (with-accepted-exit-codes
     (or 0 1)
     (run
      llvm-mc
      -triple
      bpfel
      -filetype=obj
      %{dep:wide_const.s}
      -o
      wide_const.o)))
   (diff wide_const.llvm-mc.expected wide_const.llvm-mc))))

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
    %{dep:wide_const.clang.s}
    -o
    wide_const.clang.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:wide_const.s}
    -o
    wide_const.ml.o)
   (with-stdout-to
    wide_const.clang.libbpf
    (run sh %{dep:libbpf.sh} wide_const.clang.o))
   (with-stdout-to
    wide_const.libbpf
    (run sh %{dep:libbpf.sh} wide_const.ml.o))
   (with-stdout-to
    wide_const.libbpf.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      wide_const.clang.libbpf
      wide_const.libbpf)))
   (diff wide_const.libbpf.diff.expected wide_const.libbpf.diff))))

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
    %{dep:wide_const.clang.s}
    -o
    wide_const.clang.run.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:wide_const.s}
    -o
    wide_const.ml.run.o)
   (with-stdout-to
    wide_const.clang.run
    (run oxcaml-ebpf-run wide_const.clang.run.o 5))
   (with-stdout-to
    wide_const.run
    (run oxcaml-ebpf-run wide_const.ml.run.o 5))
   (with-stdout-to
    wide_const.run.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      wide_const.clang.run
      wide_const.run)))
   (diff wide_const.run.diff.expected wide_const.run.diff))))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (targets live_across_call.s)
 (deps live_across_call.ml)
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
  (diff live_across_call.s.expected live_across_call.s)))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (progn
   (with-stdout-to
    live_across_call.clang.body
    (run sh %{dep:body.sh} %{dep:live_across_call.clang.s} live_across_call))
   (with-stdout-to
    live_across_call.body
    (run
     sh
     %{dep:body.sh}
     %{dep:live_across_call.s}
     "camlLive_across_call__live_across_call_[0-9_]+_code"))
   (with-stdout-to
    live_across_call.body.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      live_across_call.clang.body
      live_across_call.body)))
   (diff live_across_call.body.diff.expected live_across_call.body.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}))
 (alias runtest-ebpf)
 (action
  (progn
   (with-outputs-to
    live_across_call.llvm-mc
    (with-accepted-exit-codes
     (or 0 1)
     (run
      llvm-mc
      -triple
      bpfel
      -filetype=obj
      %{dep:live_across_call.s}
      -o
      live_across_call.o)))
   (diff live_across_call.llvm-mc.expected live_across_call.llvm-mc))))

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
    %{dep:live_across_call.clang.s}
    -o
    live_across_call.clang.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:live_across_call.s}
    -o
    live_across_call.ml.o)
   (with-stdout-to
    live_across_call.clang.libbpf
    (run sh %{dep:libbpf.sh} live_across_call.clang.o))
   (with-stdout-to
    live_across_call.libbpf
    (run sh %{dep:libbpf.sh} live_across_call.ml.o))
   (with-stdout-to
    live_across_call.libbpf.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      live_across_call.clang.libbpf
      live_across_call.libbpf)))
   (diff live_across_call.libbpf.diff.expected live_across_call.libbpf.diff))))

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
    %{dep:live_across_call.clang.s}
    -o
    live_across_call.clang.run.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:live_across_call.s}
    -o
    live_across_call.ml.run.o)
   (with-stdout-to
    live_across_call.clang.run
    (run oxcaml-ebpf-run live_across_call.clang.run.o 5))
   (with-stdout-to
    live_across_call.run
    (run oxcaml-ebpf-run live_across_call.ml.run.o 5))
   (with-stdout-to
    live_across_call.run.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      live_across_call.clang.run
      live_across_call.run)))
   (diff live_across_call.run.diff.expected live_across_call.run.diff))))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (targets branches.s)
 (deps branches.ml)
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
  (diff branches.s.expected branches.s)))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (progn
   (with-stdout-to
    branches.clang.body
    (run sh %{dep:body.sh} %{dep:branches.clang.s} branches))
   (with-stdout-to
    branches.body
    (run
     sh
     %{dep:body.sh}
     %{dep:branches.s}
     "camlBranches__branches_[0-9_]+_code"))
   (with-stdout-to
    branches.body.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      branches.clang.body
      branches.body)))
   (diff branches.body.diff.expected branches.body.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}))
 (alias runtest-ebpf)
 (action
  (progn
   (with-outputs-to
    branches.llvm-mc
    (with-accepted-exit-codes
     (or 0 1)
     (run
      llvm-mc
      -triple
      bpfel
      -filetype=obj
      %{dep:branches.s}
      -o
      branches.o)))
   (diff branches.llvm-mc.expected branches.llvm-mc))))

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
    %{dep:branches.clang.s}
    -o
    branches.clang.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:branches.s}
    -o
    branches.ml.o)
   (with-stdout-to
    branches.clang.libbpf
    (run sh %{dep:libbpf.sh} branches.clang.o))
   (with-stdout-to
    branches.libbpf
    (run sh %{dep:libbpf.sh} branches.ml.o))
   (with-stdout-to
    branches.libbpf.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      branches.clang.libbpf
      branches.libbpf)))
   (diff branches.libbpf.diff.expected branches.libbpf.diff))))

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
    %{dep:branches.clang.s}
    -o
    branches.clang.run.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:branches.s}
    -o
    branches.ml.run.o)
   (with-stdout-to
    branches.clang.run
    (run oxcaml-ebpf-run branches.clang.run.o 5))
   (with-stdout-to
    branches.run
    (run oxcaml-ebpf-run branches.ml.run.o 5))
   (with-stdout-to
    branches.run.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      branches.clang.run
      branches.run)))
   (diff branches.run.diff.expected branches.run.diff))))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (targets comparisons.s)
 (deps comparisons.ml)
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
  (diff comparisons.s.expected comparisons.s)))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (progn
   (with-stdout-to
    comparisons.clang.body
    (run sh %{dep:body.sh} %{dep:comparisons.clang.s} comparisons))
   (with-stdout-to
    comparisons.body
    (run
     sh
     %{dep:body.sh}
     %{dep:comparisons.s}
     "camlComparisons__comparisons_[0-9_]+_code"))
   (with-stdout-to
    comparisons.body.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      comparisons.clang.body
      comparisons.body)))
   (diff comparisons.body.diff.expected comparisons.body.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}))
 (alias runtest-ebpf)
 (action
  (progn
   (with-outputs-to
    comparisons.llvm-mc
    (with-accepted-exit-codes
     (or 0 1)
     (run
      llvm-mc
      -triple
      bpfel
      -filetype=obj
      %{dep:comparisons.s}
      -o
      comparisons.o)))
   (diff comparisons.llvm-mc.expected comparisons.llvm-mc))))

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
    %{dep:comparisons.clang.s}
    -o
    comparisons.clang.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:comparisons.s}
    -o
    comparisons.ml.o)
   (with-stdout-to
    comparisons.clang.libbpf
    (run sh %{dep:libbpf.sh} comparisons.clang.o))
   (with-stdout-to
    comparisons.libbpf
    (run sh %{dep:libbpf.sh} comparisons.ml.o))
   (with-stdout-to
    comparisons.libbpf.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      comparisons.clang.libbpf
      comparisons.libbpf)))
   (diff comparisons.libbpf.diff.expected comparisons.libbpf.diff))))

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
    %{dep:comparisons.clang.s}
    -o
    comparisons.clang.run.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:comparisons.s}
    -o
    comparisons.ml.run.o)
   (with-stdout-to
    comparisons.clang.run
    (run oxcaml-ebpf-run comparisons.clang.run.o 5))
   (with-stdout-to
    comparisons.run
    (run oxcaml-ebpf-run comparisons.ml.run.o 5))
   (with-stdout-to
    comparisons.run.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      comparisons.clang.run
      comparisons.run)))
   (diff comparisons.run.diff.expected comparisons.run.diff))))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (targets spill_across_call.s)
 (deps spill_across_call.ml)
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
  (diff spill_across_call.s.expected spill_across_call.s)))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (progn
   (with-stdout-to
    spill_across_call.clang.body
    (run sh %{dep:body.sh} %{dep:spill_across_call.clang.s} spill_across_call))
   (with-stdout-to
    spill_across_call.body
    (run
     sh
     %{dep:body.sh}
     %{dep:spill_across_call.s}
     "camlSpill_across_call__spill_across_call_[0-9_]+_code"))
   (with-stdout-to
    spill_across_call.body.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      spill_across_call.clang.body
      spill_across_call.body)))
   (diff spill_across_call.body.diff.expected spill_across_call.body.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}))
 (alias runtest-ebpf)
 (action
  (progn
   (with-outputs-to
    spill_across_call.llvm-mc
    (with-accepted-exit-codes
     (or 0 1)
     (run
      llvm-mc
      -triple
      bpfel
      -filetype=obj
      %{dep:spill_across_call.s}
      -o
      spill_across_call.o)))
   (diff spill_across_call.llvm-mc.expected spill_across_call.llvm-mc))))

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
    %{dep:spill_across_call.clang.s}
    -o
    spill_across_call.clang.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:spill_across_call.s}
    -o
    spill_across_call.ml.o)
   (with-stdout-to
    spill_across_call.clang.libbpf
    (run sh %{dep:libbpf.sh} spill_across_call.clang.o))
   (with-stdout-to
    spill_across_call.libbpf
    (run sh %{dep:libbpf.sh} spill_across_call.ml.o))
   (with-stdout-to
    spill_across_call.libbpf.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      spill_across_call.clang.libbpf
      spill_across_call.libbpf)))
   (diff spill_across_call.libbpf.diff.expected spill_across_call.libbpf.diff))))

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
    %{dep:spill_across_call.clang.s}
    -o
    spill_across_call.clang.run.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:spill_across_call.s}
    -o
    spill_across_call.ml.run.o)
   (with-stdout-to
    spill_across_call.clang.run
    (run oxcaml-ebpf-run spill_across_call.clang.run.o 5))
   (with-stdout-to
    spill_across_call.run
    (run oxcaml-ebpf-run spill_across_call.ml.run.o 5))
   (with-stdout-to
    spill_across_call.run.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      spill_across_call.clang.run
      spill_across_call.run)))
   (diff spill_across_call.run.diff.expected spill_across_call.run.diff))))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (targets spill_pressure.s)
 (deps spill_pressure.ml)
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
  (diff spill_pressure.s.expected spill_pressure.s)))

(rule
 (enabled_if
  (= %{env:ARCH=amd64} ebpf))
 (alias runtest-ebpf)
 (action
  (progn
   (with-stdout-to
    spill_pressure.clang.body
    (run sh %{dep:body.sh} %{dep:spill_pressure.clang.s} spill_pressure))
   (with-stdout-to
    spill_pressure.body
    (run
     sh
     %{dep:body.sh}
     %{dep:spill_pressure.s}
     "camlSpill_pressure__spill_pressure_[0-9_]+_code"))
   (with-stdout-to
    spill_pressure.body.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      spill_pressure.clang.body
      spill_pressure.body)))
   (diff spill_pressure.body.diff.expected spill_pressure.body.diff))))

(rule
 (enabled_if
  (and
   (= %{env:ARCH=amd64} ebpf)
   %{bin-available:llvm-mc}))
 (alias runtest-ebpf)
 (action
  (progn
   (with-outputs-to
    spill_pressure.llvm-mc
    (with-accepted-exit-codes
     (or 0 1)
     (run
      llvm-mc
      -triple
      bpfel
      -filetype=obj
      %{dep:spill_pressure.s}
      -o
      spill_pressure.o)))
   (diff spill_pressure.llvm-mc.expected spill_pressure.llvm-mc))))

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
    %{dep:spill_pressure.clang.s}
    -o
    spill_pressure.clang.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:spill_pressure.s}
    -o
    spill_pressure.ml.o)
   (with-stdout-to
    spill_pressure.clang.libbpf
    (run sh %{dep:libbpf.sh} spill_pressure.clang.o))
   (with-stdout-to
    spill_pressure.libbpf
    (run sh %{dep:libbpf.sh} spill_pressure.ml.o))
   (with-stdout-to
    spill_pressure.libbpf.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      spill_pressure.clang.libbpf
      spill_pressure.libbpf)))
   (diff spill_pressure.libbpf.diff.expected spill_pressure.libbpf.diff))))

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
    %{dep:spill_pressure.clang.s}
    -o
    spill_pressure.clang.run.o)
   (run
    llvm-mc
    -triple
    bpfel
    -filetype=obj
    %{dep:spill_pressure.s}
    -o
    spill_pressure.ml.run.o)
   (with-stdout-to
    spill_pressure.clang.run
    (run oxcaml-ebpf-run spill_pressure.clang.run.o 5))
   (with-stdout-to
    spill_pressure.run
    (run oxcaml-ebpf-run spill_pressure.ml.run.o 5))
   (with-stdout-to
    spill_pressure.run.diff
    (with-accepted-exit-codes
     (or 0 1)
     (run
      diff
      -u
      --label
      clang
      --label
      ocaml
      spill_pressure.clang.run
      spill_pressure.run)))
   (diff spill_pressure.run.diff.expected spill_pressure.run.diff))))

#!/bin/sh
# Usage: libbpf.sh OBJ
# Prints what libbpf needs from an eBPF object file: its sections, global
# symbols and license, then either the maps and programs libbpf finds (via
# `bpftool gen skeleton`) or libbpf's errors. The tests diff this listing
# between the clang and OCaml objects.
obj=$1

echo "== sections"
llvm-objdump -h "$obj" \
  | awk '$1 ~ /^[0-9]+$/ && $3 !~ /^0+$/ \
           && $2 !~ /^\.(strtab|symtab|llvm_addrsig)$/ {
           print $2 ($5 == "" ? "" : " " $5) }'

echo "== global symbols"
llvm-nm -g "$obj" | awk '{ print $(NF-1), $NF }'

echo "== license"
if llvm-objdump -h "$obj" | awk '{ print $2 }' | grep -qx license; then
  llvm-readelf -p license "$obj" | sed -n -E 's/^ *\[ *[0-9]+\] //p'
else
  echo "(none)"
fi

echo "== libbpf"
skel=$(bpftool gen skeleton "$obj" name probe 2>&1)
if [ $? -eq 0 ]; then
  printf '%s\n' "$skel" \
    | sed -n -E 's/^[[:space:]]*struct bpf_(map|program) \*([^;]*);$/\1 \2/p'
else
  printf '%s\n' "$skel" | grep -E '^(libbpf|Error):'
fi

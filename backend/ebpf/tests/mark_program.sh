#!/bin/sh
# Usage: mark_program.sh IN OUT FUNC C_FILE
# Stand-in for compiler support of program sections and licenses (step 3 of
# LIBBPF_PLAN.md). IN must be compiled with -function-sections. Renames the
# section of the function whose symbol matches the regex FUNC to the program
# section used in C_FILE (`SEC("...")` on its own line), and adds a `license`
# section with C_FILE's license string. Writes the result to OUT.
set -e
in=$1
out=$2
func=$3
c_file=$4

section=$(sed -n -E 's/^SEC\("([^"]*)"\)$/\1/p' "$c_file")
license=$(sed -n -E 's/.*SEC\("license"\) = "([^"]*)".*/\1/p' "$c_file")
old=$(llvm-objdump -h "$in" | awk '{ print $2 }' \
        | grep -E -x "\.text\.caml\.$func" || true)

for v in "$section" "$license" "$old"; do
  if [ -z "$v" ] || [ "$(printf '%s\n' "$v" | wc -l)" -ne 1 ]; then
    echo "mark_program.sh: expected one program section, license and" \
      "function section; got '$section', '$license', '$old'" >&2
    exit 1
  fi
done

printf '%s\0' "$license" > "$out.license"
llvm-objcopy --rename-section "$old=$section" \
  --add-section "license=$out.license" \
  --set-section-flags license=alloc,data "$in" "$out"
rm "$out.license"

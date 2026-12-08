/* Usage: oxcaml-ebpf-run [--nonzero-retval] OBJ N

   Loads OBJ with libbpf, runs its first program N times with
   BPF_PROG_TEST_RUN (no input), then prints the last return value and each
   global data map's contents as 64-bit words. With --nonzero-retval, prints
   only whether the return value is zero, for programs whose result varies.

   Needs CAP_BPF. The ebpf tests use it if it is on the PATH. To install it
   so that only your group can run it (setcap must come last, as changing
   the owner clears capabilities):
     cc -O2 -o /tmp/oxcaml-ebpf-run backend/ebpf/tests/ebpf_run.c -lbpf
     sudo install -o root -g "$(id -gn)" -m 750 /tmp/oxcaml-ebpf-run \
       /usr/local/bin/
     sudo setcap cap_bpf,cap_perfmon+ep /usr/local/bin/oxcaml-ebpf-run
   Reinstall after changing this file. */

#include <bpf/bpf.h>
#include <bpf/libbpf.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int print_warnings(enum libbpf_print_level level, const char *fmt,
                          va_list args) {
  if (level != LIBBPF_WARN) return 0;
  return vfprintf(stderr, fmt, args);
}

static int usage(const char *argv0) {
  fprintf(stderr, "usage: %s [--nonzero-retval] OBJ N\n", argv0);
  return 2;
}

int main(int argc, char **argv) {
  int nonzero_retval = 0;
  int arg = 1;
  if (arg < argc && strcmp(argv[arg], "--nonzero-retval") == 0) {
    nonzero_retval = 1;
    arg++;
  }
  if (argc - arg != 2) return usage(argv[0]);
  const char *path = argv[arg];
  int n = atoi(argv[arg + 1]);
  if (n <= 0) return usage(argv[0]);

  libbpf_set_print(print_warnings);
  struct bpf_object *obj = bpf_object__open_file(path, NULL);
  if (!obj) {
    perror("bpf_object__open_file");
    return 1;
  }
  if (bpf_object__load(obj)) {
    perror("bpf_object__load");
    return 1;
  }
  struct bpf_program *prog = bpf_object__next_program(obj, NULL);
  if (!prog) {
    fprintf(stderr, "%s: no program\n", path);
    return 1;
  }
  int fd = bpf_program__fd(prog);
  LIBBPF_OPTS(bpf_test_run_opts, opts);
  for (int i = 0; i < n; i++) {
    if (bpf_prog_test_run_opts(fd, &opts)) {
      perror("bpf_prog_test_run_opts");
      return 1;
    }
  }
  if (nonzero_retval)
    printf("retval %s\n", opts.retval ? "nonzero" : "0");
  else
    printf("retval %u\n", opts.retval);

  struct bpf_map *map;
  bpf_object__for_each_map(map, obj) {
    size_t size = bpf_map__value_size(map);
    unsigned char *value = calloc(1, size);
    uint32_t key = 0;
    if (!value
        || bpf_map__lookup_elem(map, &key, sizeof key, value, size, 0)) {
      perror("bpf_map__lookup_elem");
      return 1;
    }
    const char *name = bpf_map__name(map);
    const char *dot = strchr(name, '.');
    printf("map %s:", dot ? dot : name);
    for (size_t off = 0; off + 8 <= size; off += 8) {
      uint64_t word;
      memcpy(&word, value + off, 8);
      printf(" %llu", (unsigned long long)word);
    }
    printf("\n");
    free(value);
  }
  bpf_object__close(obj);
  return 0;
}

#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

__u64 wide = 0;
__u64 narrow = 0;

SEC("syscall")
int wide_const(void *ctx)
{
    wide = 0x80000000ULL;
    narrow = -0x80000000LL;
    return 0;
}

char LICENSE[] SEC("license") = "GPL";

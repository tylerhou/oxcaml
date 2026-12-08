#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

__u64 a = 0;
__u64 b = 0;

SEC("syscall")
int live_across_call(void *ctx)
{
    __u64 x = a + 1;
    __u64 y = b + 2;
    bpf_ktime_get_ns();
    a = x;
    b = y;
    return 0;
}

char LICENSE[] SEC("license") = "GPL";

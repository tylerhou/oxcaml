#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

__u64 a = 0;
__u64 b = 1;
__u64 c = 2;
__u64 d = 3;
__u64 e = 4;
__u64 f = 5;

SEC("syscall")
int spill_across_call(void *ctx)
{
    __u64 x0 = a + 1;
    __u64 x1 = b + 2;
    __u64 x2 = c + 3;
    __u64 x3 = d + 4;
    __u64 x4 = e + 5;
    __u64 x5 = f + 6;
    bpf_ktime_get_ns();
    a = x1;
    b = x2;
    c = x3;
    d = x4;
    e = x5;
    f = x0;
    return 0;
}

char LICENSE[] SEC("license") = "GPL";

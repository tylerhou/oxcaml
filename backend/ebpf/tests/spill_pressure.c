#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

__u64 a = 0;
__u64 b = 1;
__u64 c = 2;
__u64 d = 3;
__u64 e = 4;
__u64 f = 5;
__u64 g = 6;
__u64 h = 7;
__u64 i = 8;
__u64 j = 9;
__u64 k = 10;
__u64 l = 11;

SEC("syscall")
int spill_pressure(void *ctx)
{
    __u64 x0 = a + 1;
    __u64 x1 = b + 2;
    __u64 x2 = c + 3;
    __u64 x3 = d + 4;
    __u64 x4 = e + 5;
    __u64 x5 = f + 6;
    __u64 x6 = g + 7;
    __u64 x7 = h + 8;
    __u64 x8 = i + 9;
    __u64 x9 = j + 10;
    __u64 x10 = k + 11;
    __u64 x11 = l + 12;
    a = x1;
    b = x2;
    c = x3;
    d = x4;
    e = x5;
    f = x6;
    g = x7;
    h = x8;
    i = x9;
    j = x10;
    k = x11;
    l = x0;
    return 0;
}

char LICENSE[] SEC("license") = "GPL";

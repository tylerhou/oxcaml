#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

__s64 a = 3, b = -7, c = 3;
__u64 flag = 0;

struct { __u64 reg, imm, misc; } results;

SEC("syscall")
int comparisons(void *ctx)
{
    __u64 bits;
    bits = 0;
    bits += (__u64)(a == b) << 0;
    bits += (__u64)(a != b) << 1;
    bits += (__u64)(a < b) << 2;
    bits += (__u64)(a > b) << 3;
    bits += (__u64)(a <= b) << 4;
    bits += (__u64)(a >= b) << 5;
    bits += (__u64)((__u64)a < (__u64)b) << 6;
    bits += (__u64)((__u64)a > (__u64)b) << 7;
    bits += (__u64)((__u64)a <= (__u64)b) << 8;
    bits += (__u64)((__u64)a >= (__u64)b) << 9;
    bits += (__u64)(b == a) << 10;
    bits += (__u64)(b != a) << 11;
    bits += (__u64)(b < a) << 12;
    bits += (__u64)(b > a) << 13;
    bits += (__u64)(b <= a) << 14;
    bits += (__u64)(b >= a) << 15;
    bits += (__u64)((__u64)b < (__u64)a) << 16;
    bits += (__u64)((__u64)b > (__u64)a) << 17;
    bits += (__u64)((__u64)b <= (__u64)a) << 18;
    bits += (__u64)((__u64)b >= (__u64)a) << 19;
    bits += (__u64)(a == c) << 20;
    bits += (__u64)(a != c) << 21;
    bits += (__u64)(a < c) << 22;
    bits += (__u64)(a > c) << 23;
    bits += (__u64)(a <= c) << 24;
    bits += (__u64)(a >= c) << 25;
    bits += (__u64)((__u64)a < (__u64)c) << 26;
    bits += (__u64)((__u64)a > (__u64)c) << 27;
    bits += (__u64)((__u64)a <= (__u64)c) << 28;
    bits += (__u64)((__u64)a >= (__u64)c) << 29;
    results.reg = bits;
    bits = 0;
    bits += (__u64)(a == 3) << 0;
    bits += (__u64)(a != 3) << 1;
    bits += (__u64)(a < 3) << 2;
    bits += (__u64)(a > 3) << 3;
    bits += (__u64)(a <= 3) << 4;
    bits += (__u64)(a >= 3) << 5;
    bits += (__u64)((__u64)a < (__u64)3) << 6;
    bits += (__u64)((__u64)a > (__u64)3) << 7;
    bits += (__u64)((__u64)a <= (__u64)3) << 8;
    bits += (__u64)((__u64)a >= (__u64)3) << 9;
    bits += (__u64)(a == -7) << 10;
    bits += (__u64)(a != -7) << 11;
    bits += (__u64)(a < -7) << 12;
    bits += (__u64)(a > -7) << 13;
    bits += (__u64)(a <= -7) << 14;
    bits += (__u64)(a >= -7) << 15;
    bits += (__u64)((__u64)a < (__u64)-7) << 16;
    bits += (__u64)((__u64)a > (__u64)-7) << 17;
    bits += (__u64)((__u64)a <= (__u64)-7) << 18;
    bits += (__u64)((__u64)a >= (__u64)-7) << 19;
    bits += (__u64)(b == 3) << 20;
    bits += (__u64)(b != 3) << 21;
    bits += (__u64)(b < 3) << 22;
    bits += (__u64)(b > 3) << 23;
    bits += (__u64)(b <= 3) << 24;
    bits += (__u64)(b >= 3) << 25;
    bits += (__u64)((__u64)b < (__u64)3) << 26;
    bits += (__u64)((__u64)b > (__u64)3) << 27;
    bits += (__u64)((__u64)b <= (__u64)3) << 28;
    bits += (__u64)((__u64)b >= (__u64)3) << 29;
    results.imm = bits;
    flag = b < a;
    results.misc = flag;
    return 0;
}

char LICENSE[] SEC("license") = "GPL";

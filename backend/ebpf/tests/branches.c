#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

__s64 a = 3, b = -7, c = 3;
__u64 flag = 1;
__s64 small = 2;

struct { __u64 reg, imm, misc; } results;

#define BIT(cond, k) if (cond) bits += 1ULL << (k)

SEC("syscall")
int branches(void *ctx)
{
    __u64 bits;
    bits = 0;
    BIT(a == b, 0);
    BIT(a != b, 1);
    BIT(a < b, 2);
    BIT(a > b, 3);
    BIT(a <= b, 4);
    BIT(a >= b, 5);
    BIT((__u64)a < (__u64)b, 6);
    BIT((__u64)a > (__u64)b, 7);
    BIT((__u64)a <= (__u64)b, 8);
    BIT((__u64)a >= (__u64)b, 9);
    BIT(b == a, 10);
    BIT(b != a, 11);
    BIT(b < a, 12);
    BIT(b > a, 13);
    BIT(b <= a, 14);
    BIT(b >= a, 15);
    BIT((__u64)b < (__u64)a, 16);
    BIT((__u64)b > (__u64)a, 17);
    BIT((__u64)b <= (__u64)a, 18);
    BIT((__u64)b >= (__u64)a, 19);
    BIT(a == c, 20);
    BIT(a != c, 21);
    BIT(a < c, 22);
    BIT(a > c, 23);
    BIT(a <= c, 24);
    BIT(a >= c, 25);
    BIT((__u64)a < (__u64)c, 26);
    BIT((__u64)a > (__u64)c, 27);
    BIT((__u64)a <= (__u64)c, 28);
    BIT((__u64)a >= (__u64)c, 29);
    results.reg = bits;
    bits = 0;
    BIT(a == 3, 0);
    BIT(a != 3, 1);
    BIT(a < 3, 2);
    BIT(a > 3, 3);
    BIT(a <= 3, 4);
    BIT(a >= 3, 5);
    BIT((__u64)a < (__u64)3, 6);
    BIT((__u64)a > (__u64)3, 7);
    BIT((__u64)a <= (__u64)3, 8);
    BIT((__u64)a >= (__u64)3, 9);
    BIT(a == -7, 10);
    BIT(a != -7, 11);
    BIT(a < -7, 12);
    BIT(a > -7, 13);
    BIT(a <= -7, 14);
    BIT(a >= -7, 15);
    BIT((__u64)a < (__u64)-7, 16);
    BIT((__u64)a > (__u64)-7, 17);
    BIT((__u64)a <= (__u64)-7, 18);
    BIT((__u64)a >= (__u64)-7, 19);
    BIT(b == 3, 20);
    BIT(b != 3, 21);
    BIT(b < 3, 22);
    BIT(b > 3, 23);
    BIT(b <= 3, 24);
    BIT(b >= 3, 25);
    BIT((__u64)b < (__u64)3, 26);
    BIT((__u64)b > (__u64)3, 27);
    BIT((__u64)b <= (__u64)3, 28);
    BIT((__u64)b >= (__u64)3, 29);
    results.imm = bits;
    bits = 0;
    BIT(((small << 1) | 1) & 1, 0);
    BIT(!(((small << 1) | 1) & 1), 1);
    BIT(flag, 2);
    BIT(!flag, 3);
    switch (small) {
    case 0: bits += 1 << 4; break;
    case 1: bits += 1 << 5; break;
    case 2: bits += 1 << 6; break;
    default: bits += 1 << 7; break;
    }
    switch (small) {
    case 0: bits += 1 << 8; break;
    case 1: bits += 1 << 9; break;
    case 2: bits += 1 << 10; break;
    case 3: bits += 1 << 11; break;
    case 4: bits += 1 << 12; break;
    default: bits += 1 << 13; break;
    }
    results.misc = bits;
    return 0;
}

char LICENSE[] SEC("license") = "GPL";

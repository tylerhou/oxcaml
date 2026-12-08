#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

SEC("syscall")
long external_call(void *ctx)
{
    return bpf_ktime_get_ns();
}

char LICENSE[] SEC("license") = "GPL";

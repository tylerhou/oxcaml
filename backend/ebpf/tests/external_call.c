#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

SEC("tracepoint/syscalls/sys_enter_execve")
long external_call(void *ctx)
{
    return bpf_ktime_get_ns();
}

char LICENSE[] SEC("license") = "GPL";

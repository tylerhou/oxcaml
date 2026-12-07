#include <linux/bpf.h>
#include <bpf/bpf_helpers.h>

__u64 exec_count = 0;
__u64 weighted = 0;

SEC("tracepoint/syscalls/sys_enter_execve")
int count_exec(void *ctx)
{
    __u64 n = exec_count + 1;
    exec_count = n;
    weighted += n * 3 + 1;
    return 0;
}

char LICENSE[] SEC("license") = "GPL";

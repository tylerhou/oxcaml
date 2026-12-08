external ktime_get_ns : unit -> (int64[@unboxed])
  = "bpf_ktime_get_ns_byte" "bpf_ktime_get_ns"
[@@noalloc]

external unbox : int64 -> int64_u = "%unbox_int64"

let[@ebpf.program "syscall"] external_call _ctx =
  unbox (ktime_get_ns ())

[@@@ebpf.license "GPL"]

external box : int64_u -> int64 = "%box_int64"

external unbox : int64 -> int64_u = "%unbox_int64"

external add : int64 -> int64 -> int64 = "%int64_add"

let ( + ) x y = unbox (add (box x) (box y))

external ktime_get_ns : unit -> (int64[@unboxed])
  = "bpf_ktime_get_ns_byte" "bpf_ktime_get_ns"
[@@noalloc]

type counter = { mutable value : int64_u }

module Counters = struct
  let a = { value = #0L }

  let b = { value = #0L }
end [@@static]

let[@ebpf.program "syscall"] live_across_call _ctx =
  let x = Counters.a.value + #1L in
  let y = Counters.b.value + #2L in
  let _ = ktime_get_ns () in
  Counters.a.value <- x;
  Counters.b.value <- y;
  #0L

[@@@ebpf.license "GPL"]

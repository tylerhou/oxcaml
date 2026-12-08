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

  let b = { value = #1L }

  let c = { value = #2L }

  let d = { value = #3L }

  let e = { value = #4L }

  let f = { value = #5L }
end [@@static]

let[@ebpf.program "syscall"] spill_across_call _ctx =
  let x0 = Counters.a.value + #1L in
  let x1 = Counters.b.value + #2L in
  let x2 = Counters.c.value + #3L in
  let x3 = Counters.d.value + #4L in
  let x4 = Counters.e.value + #5L in
  let x5 = Counters.f.value + #6L in
  let _ = ktime_get_ns () in
  Counters.a.value <- x1;
  Counters.b.value <- x2;
  Counters.c.value <- x3;
  Counters.d.value <- x4;
  Counters.e.value <- x5;
  Counters.f.value <- x0;
  #0L

[@@@ebpf.license "GPL"]

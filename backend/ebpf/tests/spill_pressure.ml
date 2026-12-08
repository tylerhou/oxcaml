external box : int64_u -> int64 = "%box_int64"

external unbox : int64 -> int64_u = "%unbox_int64"

external add : int64 -> int64 -> int64 = "%int64_add"

let ( + ) x y = unbox (add (box x) (box y))

type counter = { mutable value : int64_u }

module Counters = struct
  let a = { value = #0L }

  let b = { value = #1L }

  let c = { value = #2L }

  let d = { value = #3L }

  let e = { value = #4L }

  let f = { value = #5L }

  let g = { value = #6L }

  let h = { value = #7L }

  let i = { value = #8L }

  let j = { value = #9L }

  let k = { value = #10L }

  let l = { value = #11L }
end [@@static]

let[@ebpf.program "syscall"] spill_pressure _ctx =
  let x0 = Counters.a.value + #1L in
  let x1 = Counters.b.value + #2L in
  let x2 = Counters.c.value + #3L in
  let x3 = Counters.d.value + #4L in
  let x4 = Counters.e.value + #5L in
  let x5 = Counters.f.value + #6L in
  let x6 = Counters.g.value + #7L in
  let x7 = Counters.h.value + #8L in
  let x8 = Counters.i.value + #9L in
  let x9 = Counters.j.value + #10L in
  let x10 = Counters.k.value + #11L in
  let x11 = Counters.l.value + #12L in
  Counters.a.value <- x1;
  Counters.b.value <- x2;
  Counters.c.value <- x3;
  Counters.d.value <- x4;
  Counters.e.value <- x5;
  Counters.f.value <- x6;
  Counters.g.value <- x7;
  Counters.h.value <- x8;
  Counters.i.value <- x9;
  Counters.j.value <- x10;
  Counters.k.value <- x11;
  Counters.l.value <- x0;
  #0L

[@@@ebpf.license "GPL"]

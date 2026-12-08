external box : int64_u -> int64 = "%box_int64"

external unbox : int64 -> int64_u = "%unbox_int64"

external add : int64 -> int64 -> int64 = "%int64_add"

external mul : int64 -> int64 -> int64 = "%int64_mul"

let ( + ) x y = unbox (add (box x) (box y))

let ( * ) x y = unbox (mul (box x) (box y))

type counter = { mutable value : int64_u }

module Counters = struct
  let exec_count = { value = #0L }

  let weighted = { value = #0L }
end [@@static]

let[@ebpf.program "tracepoint/syscalls/sys_enter_execve"] count_exec _ctx =
  let n = Counters.exec_count.value + #1L in
  Counters.exec_count.value <- n;
  Counters.weighted.value <- Counters.weighted.value + (n * #3L) + #1L;
  0

[@@@ebpf.license "GPL"]

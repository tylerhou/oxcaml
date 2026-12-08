type counter = { mutable value : int64_u }

module Constants = struct
  let wide = { value = #0L }

  let narrow = { value = #0L }
end [@@static]

let[@ebpf.program "syscall"] wide_const _ctx =
  Constants.wide.value <- #0x8000_0000L;
  Constants.narrow.value <- -#0x8000_0000L;
  #0L

[@@@ebpf.license "GPL"]

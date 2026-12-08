external box : int64_u -> int64 = "%box_int64"

external unbox : int64 -> int64_u = "%unbox_int64"

external add : int64 -> int64 -> int64 = "%int64_add"

let ( + ) x y = unbox (add (box x) (box y))

external ( ~- ) : int64_u -> int64_u = "%int64#_neg"

external eq : int64_u -> int64_u -> bool = "%int64#_equal"

external ne : int64_u -> int64_u -> bool = "%int64#_notequal"

external lt : int64_u -> int64_u -> bool = "%int64#_lessthan"

external gt : int64_u -> int64_u -> bool = "%int64#_greaterthan"

external le : int64_u -> int64_u -> bool = "%int64#_lessequal"

external ge : int64_u -> int64_u -> bool = "%int64#_greaterequal"

external ult : int64_u -> int64_u -> bool = "%int64#_unsigned_lessthan"

external ugt : int64_u -> int64_u -> bool = "%int64#_unsigned_greaterthan"

external ule : int64_u -> int64_u -> bool = "%int64#_unsigned_lessequal"

external uge : int64_u -> int64_u -> bool = "%int64#_unsigned_greaterequal"

external is_int : int -> bool = "%obj_is_int"

external not : bool -> bool = "%boolnot"

type numbers =
  { mutable a : int64_u;
    mutable b : int64_u;
    mutable c : int64_u
  }

type flags =
  { mutable flag : bool;
    mutable small : int
  }

type results =
  { mutable reg : int64_u;
    mutable imm : int64_u;
    mutable misc : int64_u
  }

module S = struct
  let numbers = { a = #3L; b = -#7L; c = #3L }

  let flags = { flag = true; small = 2 }

  let results = { reg = #0L; imm = #0L; misc = #0L }
end [@@static]

let[@ebpf.program "syscall"] branches _ctx =
  let i = S.numbers in
  let f = S.flags in
  let bits = #0L in
  let bits = if eq i.a i.b then bits + #1L else bits in
  let bits = if ne i.a i.b then bits + #2L else bits in
  let bits = if lt i.a i.b then bits + #4L else bits in
  let bits = if gt i.a i.b then bits + #8L else bits in
  let bits = if le i.a i.b then bits + #16L else bits in
  let bits = if ge i.a i.b then bits + #32L else bits in
  let bits = if ult i.a i.b then bits + #64L else bits in
  let bits = if ugt i.a i.b then bits + #128L else bits in
  let bits = if ule i.a i.b then bits + #256L else bits in
  let bits = if uge i.a i.b then bits + #512L else bits in
  let bits = if eq i.b i.a then bits + #1024L else bits in
  let bits = if ne i.b i.a then bits + #2048L else bits in
  let bits = if lt i.b i.a then bits + #4096L else bits in
  let bits = if gt i.b i.a then bits + #8192L else bits in
  let bits = if le i.b i.a then bits + #16384L else bits in
  let bits = if ge i.b i.a then bits + #32768L else bits in
  let bits = if ult i.b i.a then bits + #65536L else bits in
  let bits = if ugt i.b i.a then bits + #131072L else bits in
  let bits = if ule i.b i.a then bits + #262144L else bits in
  let bits = if uge i.b i.a then bits + #524288L else bits in
  let bits = if eq i.a i.c then bits + #1048576L else bits in
  let bits = if ne i.a i.c then bits + #2097152L else bits in
  let bits = if lt i.a i.c then bits + #4194304L else bits in
  let bits = if gt i.a i.c then bits + #8388608L else bits in
  let bits = if le i.a i.c then bits + #16777216L else bits in
  let bits = if ge i.a i.c then bits + #33554432L else bits in
  let bits = if ult i.a i.c then bits + #67108864L else bits in
  let bits = if ugt i.a i.c then bits + #134217728L else bits in
  let bits = if ule i.a i.c then bits + #268435456L else bits in
  let bits = if uge i.a i.c then bits + #536870912L else bits in
  S.results.reg <- bits;
  let bits = #0L in
  let bits = if eq i.a #3L then bits + #1L else bits in
  let bits = if ne i.a #3L then bits + #2L else bits in
  let bits = if lt i.a #3L then bits + #4L else bits in
  let bits = if gt i.a #3L then bits + #8L else bits in
  let bits = if le i.a #3L then bits + #16L else bits in
  let bits = if ge i.a #3L then bits + #32L else bits in
  let bits = if ult i.a #3L then bits + #64L else bits in
  let bits = if ugt i.a #3L then bits + #128L else bits in
  let bits = if ule i.a #3L then bits + #256L else bits in
  let bits = if uge i.a #3L then bits + #512L else bits in
  let bits = if eq i.a (-#7L) then bits + #1024L else bits in
  let bits = if ne i.a (-#7L) then bits + #2048L else bits in
  let bits = if lt i.a (-#7L) then bits + #4096L else bits in
  let bits = if gt i.a (-#7L) then bits + #8192L else bits in
  let bits = if le i.a (-#7L) then bits + #16384L else bits in
  let bits = if ge i.a (-#7L) then bits + #32768L else bits in
  let bits = if ult i.a (-#7L) then bits + #65536L else bits in
  let bits = if ugt i.a (-#7L) then bits + #131072L else bits in
  let bits = if ule i.a (-#7L) then bits + #262144L else bits in
  let bits = if uge i.a (-#7L) then bits + #524288L else bits in
  let bits = if eq i.b #3L then bits + #1048576L else bits in
  let bits = if ne i.b #3L then bits + #2097152L else bits in
  let bits = if lt i.b #3L then bits + #4194304L else bits in
  let bits = if gt i.b #3L then bits + #8388608L else bits in
  let bits = if le i.b #3L then bits + #16777216L else bits in
  let bits = if ge i.b #3L then bits + #33554432L else bits in
  let bits = if ult i.b #3L then bits + #67108864L else bits in
  let bits = if ugt i.b #3L then bits + #134217728L else bits in
  let bits = if ule i.b #3L then bits + #268435456L else bits in
  let bits = if uge i.b #3L then bits + #536870912L else bits in
  S.results.imm <- bits;
  let bits = #0L in
  let bits = if is_int f.small then bits + #1L else bits in
  let bits = if not (is_int f.small) then bits + #2L else bits in
  let bits = if f.flag then bits + #4L else bits in
  let bits = if not f.flag then bits + #8L else bits in
  let bits =
    match f.small with
    | 0 -> bits + #16L
    | 1 -> bits + #32L
    | 2 -> bits + #64L
    | _ -> bits + #128L
  in
  let bits =
    match f.small with
    | 0 -> bits + #256L
    | 1 -> bits + #512L
    | 2 -> bits + #1024L
    | 3 -> bits + #2048L
    | 4 -> bits + #4096L
    | _ -> bits + #8192L
  in
  S.results.misc <- bits;
  #0L

[@@@ebpf.license "GPL"]

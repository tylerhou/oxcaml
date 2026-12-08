external box : int64_u -> int64 = "%box_int64"

external unbox : int64 -> int64_u = "%unbox_int64"

external add : int64 -> int64 -> int64 = "%int64_add"

external mul : int64 -> int64 -> int64 = "%int64_mul"

external int64_of_int : int -> int64 = "%int64_of_int"

external int_of_bool : bool -> int = "%identity"

let ( + ) x y = unbox (add (box x) (box y))

let ( * ) x y = unbox (mul (box x) (box y))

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

let ( < ) x y = lt x y

let bit b k = unbox (int64_of_int (int_of_bool b)) * k

type numbers =
  { mutable a : int64_u;
    mutable b : int64_u;
    mutable c : int64_u
  }

type flags = { mutable flag : bool }

type results =
  { mutable reg : int64_u;
    mutable imm : int64_u;
    mutable misc : int64_u
  }

module S = struct
  let numbers = { a = #3L; b = -#7L; c = #3L }

  let flags = { flag = false }

  let results = { reg = #0L; imm = #0L; misc = #0L }
end [@@static]

let[@ebpf.program "syscall"] comparisons _ctx =
  let i = S.numbers in
  let bits = #0L in
  let bits = bit (eq i.a i.b) #1L + bits in
  let bits = bit (ne i.a i.b) #2L + bits in
  let bits = bit (lt i.a i.b) #4L + bits in
  let bits = bit (gt i.a i.b) #8L + bits in
  let bits = bit (le i.a i.b) #16L + bits in
  let bits = bit (ge i.a i.b) #32L + bits in
  let bits = bit (ult i.a i.b) #64L + bits in
  let bits = bit (ugt i.a i.b) #128L + bits in
  let bits = bit (ule i.a i.b) #256L + bits in
  let bits = bit (uge i.a i.b) #512L + bits in
  let bits = bit (eq i.b i.a) #1024L + bits in
  let bits = bit (ne i.b i.a) #2048L + bits in
  let bits = bit (lt i.b i.a) #4096L + bits in
  let bits = bit (gt i.b i.a) #8192L + bits in
  let bits = bit (le i.b i.a) #16384L + bits in
  let bits = bit (ge i.b i.a) #32768L + bits in
  let bits = bit (ult i.b i.a) #65536L + bits in
  let bits = bit (ugt i.b i.a) #131072L + bits in
  let bits = bit (ule i.b i.a) #262144L + bits in
  let bits = bit (uge i.b i.a) #524288L + bits in
  let bits = bit (eq i.a i.c) #1048576L + bits in
  let bits = bit (ne i.a i.c) #2097152L + bits in
  let bits = bit (lt i.a i.c) #4194304L + bits in
  let bits = bit (gt i.a i.c) #8388608L + bits in
  let bits = bit (le i.a i.c) #16777216L + bits in
  let bits = bit (ge i.a i.c) #33554432L + bits in
  let bits = bit (ult i.a i.c) #67108864L + bits in
  let bits = bit (ugt i.a i.c) #134217728L + bits in
  let bits = bit (ule i.a i.c) #268435456L + bits in
  let bits = bit (uge i.a i.c) #536870912L + bits in
  S.results.reg <- bits;
  let bits = #0L in
  let bits = bit (eq i.a #3L) #1L + bits in
  let bits = bit (ne i.a #3L) #2L + bits in
  let bits = bit (lt i.a #3L) #4L + bits in
  let bits = bit (gt i.a #3L) #8L + bits in
  let bits = bit (le i.a #3L) #16L + bits in
  let bits = bit (ge i.a #3L) #32L + bits in
  let bits = bit (ult i.a #3L) #64L + bits in
  let bits = bit (ugt i.a #3L) #128L + bits in
  let bits = bit (ule i.a #3L) #256L + bits in
  let bits = bit (uge i.a #3L) #512L + bits in
  let bits = bit (eq i.a (-#7L)) #1024L + bits in
  let bits = bit (ne i.a (-#7L)) #2048L + bits in
  let bits = bit (lt i.a (-#7L)) #4096L + bits in
  let bits = bit (gt i.a (-#7L)) #8192L + bits in
  let bits = bit (le i.a (-#7L)) #16384L + bits in
  let bits = bit (ge i.a (-#7L)) #32768L + bits in
  let bits = bit (ult i.a (-#7L)) #65536L + bits in
  let bits = bit (ugt i.a (-#7L)) #131072L + bits in
  let bits = bit (ule i.a (-#7L)) #262144L + bits in
  let bits = bit (uge i.a (-#7L)) #524288L + bits in
  let bits = bit (eq i.b #3L) #1048576L + bits in
  let bits = bit (ne i.b #3L) #2097152L + bits in
  let bits = bit (lt i.b #3L) #4194304L + bits in
  let bits = bit (gt i.b #3L) #8388608L + bits in
  let bits = bit (le i.b #3L) #16777216L + bits in
  let bits = bit (ge i.b #3L) #33554432L + bits in
  let bits = bit (ult i.b #3L) #67108864L + bits in
  let bits = bit (ugt i.b #3L) #134217728L + bits in
  let bits = bit (ule i.b #3L) #268435456L + bits in
  let bits = bit (uge i.b #3L) #536870912L + bits in
  S.results.imm <- bits;
  S.flags.flag <- i.b < i.a;
  S.results.misc <- bit S.flags.flag #1L;
  #0L

[@@@ebpf.license "GPL"]

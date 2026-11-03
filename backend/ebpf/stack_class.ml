open! Int_replace_polymorphic_compare [@@ocaml.warning "-66"]

module T = struct
  type t = Int64

  let all = [Int64]

  let frame_order = [| Int64 |]

  let equal : t -> t -> bool =
   fun left right -> match left, right with Int64, Int64 -> true

  let hash : t -> int = function Int64 -> 0

  let tag : t -> string = function Int64 -> "i"

  let print : Format.formatter -> t -> unit =
   fun ppf stack_class ->
    Format.fprintf ppf "%s" (match stack_class with Int64 -> "int64")

  let size_in_bytes : t -> int = function Int64 -> 8

  let of_machtype : Cmm.machtype_component -> t = function
    | Val | Int | Addr -> Int64
    | Float | Float32 -> Misc.fatal_error "Floats not supported in eBPF"
    | Vec128 | Vec256 | Vec512 | Mask ->
      Misc.fatal_error "Vecs not supported in eBPF"
    | Valx2 -> Misc.fatal_error "Valx2 not supported in eBPF"
end

include T
module Tbl = Stack_class_utils.Make_tbl (T)

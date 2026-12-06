[@@@ocaml.warning "+a-40-42"]

open! Int_replace_polymorphic_compare [@@ocaml.warning "-66"]

(* Vectors are unsupported in eBPF. *)
let vector_width_in_bits = 0

(* Vectors are unsupported in eBPF. *)
let vectorize_operation _ ~arg_count:_ ~res_count:_ ~alignment_in_bytes:_
    (_ : Operation.t list) :
    Vectorize_utils.Vectorized_instruction.t list option =
  None

[@@@ocaml.warning "+a-40-41-42"]

open! Int_replace_polymorphic_compare [@@ocaml.warning "-66"]

(* Stack checks are unsupported in eBPF. *)
let stack_threshold_size = Config.stack_threshold * 8 (* bytes *)

(* Stack checks are unsupported in eBPF. *)
let linear : Linear.fundecl -> Linear.fundecl = fun fundecl -> fundecl

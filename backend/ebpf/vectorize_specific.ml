[@@@ocaml.warning "+a-40-42"]

open! Int_replace_polymorphic_compare [@@ocaml.warning "-66"]
module Memory_access = Vectorize_utils.Memory_access

let memory_access : Arch.specific_operation -> Memory_access.t option = function
  | Ibswap _ -> None

let is_seed_store : Arch.specific_operation -> _ = function Ibswap _ -> None

open! Int_replace_polymorphic_compare [@@ocaml.warning "-66"]

module T = struct
  type reg_class = Int64

  type[@ocamlformat "disable"] phys_reg =
    | R0
    | R1 | R2 | R3 | R4 | R5   (* arguments *)
    | R6 | R7 | R8 | R9        (* callee saved *)
    | R10

  module Reg_class = struct
    type t = reg_class

    let all = [Int64]

    let of_machtype typ =
      match (typ : Cmm.machtype_component) with
      | Val | Int | Addr -> Int64
      | Float | Float32 -> Misc.fatal_error "Floats not supported in eBPF"
      | Vec128 | Vec256 | Vec512 | Mask ->
        Misc.fatal_error "Vecs not supported in eBPF"
      | Valx2 -> Misc.fatal_error "Valx2 not supported in eBPF"

    let[@inline] to_int : t -> int = function Int64 -> 0

    let hash = to_int

    let equal l r = Int.equal (to_int l) (to_int r)

    let print ppf reg_class =
      Format.fprintf ppf "%s" (match reg_class with Int64 -> "int64")
  end

  module Phys_reg = struct
    type t = phys_reg

    let[@ocamlformat "disable"] to_int = function
      | R0 -> 0 | R1 -> 1 | R2 -> 2 | R3 -> 3
      | R4 -> 4 | R5 -> 5 | R6 -> 6 | R7 -> 7
      | R8 -> 8 | R9 -> 9 | R10 -> 10

    let[@ocamlformat "disable"] name = function
      | R0 -> "r0" | R1 -> "r1" | R2 -> "r2" | R3 -> "r3"
      | R4 -> "r4" | R5 -> "r5" | R6 -> "r6" | R7 -> "r7"
      | R8 -> "r8" | R9 -> "r9" | R10 -> "r10"

    include Identifiable.Make (struct
      type t = phys_reg

      let hash = to_int

      let equal l r = Int.equal (to_int l) (to_int r)

      let compare l r = Int.compare (to_int l) (to_int r)

      let output chan t = Out_channel.output_string chan (name t)

      let print ppf t = Format.pp_print_string ppf (name t)
    end)

    let[@inline] reg_class = function
      | R0 | R1 | R2 | R3 | R4 | R5 | R6 | R7 | R8 | R9 | R10 -> Int64
  end

  let check_typ_reg_class typ phys_reg =
    let typ_reg_class = Reg_class.of_machtype typ in
    let phys_reg_reg_class = Phys_reg.reg_class phys_reg in
    if not (Reg_class.equal typ_reg_class phys_reg_reg_class)
    then
      Misc.fatal_errorf
        "Class %a of register %a does not match class %a of type"
        Reg_class.print phys_reg_reg_class Phys_reg.print phys_reg
        Reg_class.print typ_reg_class

  let register_name (typ : Cmm.machtype_component) phys_reg =
    check_typ_reg_class typ phys_reg;
    Phys_reg.name phys_reg

  let[@inline] registers = function
    | Int64 -> [| R0; R1; R2; R3; R4; R5; R6; R7; R8; R9; R10 |]

  let[@inline] available_registers = function
    (* r10 is a read-only register that stores the frame base pointer *)
    | Int64 -> [| R0; R1; R2; R3; R4; R5; R6; R7; R8; R9 |]

  let num_available_registers reg_class =
    Array.length (available_registers reg_class)

  let first_in_class reg_class = Phys_reg.to_int (registers reg_class).(0)

  let index_in_class phys_reg =
    let reg_class = Phys_reg.reg_class phys_reg in
    Phys_reg.to_int phys_reg - first_in_class reg_class

  let[@ocamlformat "disable"] dwarf_reg_number typ phys_reg =
    check_typ_reg_class typ phys_reg;
    match Reg_class.of_machtype typ with
    | Int64 -> (
      match phys_reg with
      | R0 -> 0 | R1 -> 1 | R2 -> 2 | R3 -> 3
      | R4 -> 4 | R5 -> 5 | R6 -> 6 | R7 -> 7
      | R8 -> 8 | R9 -> 9 | R10 -> 10)
end

include T
module Reg_class_tbl = Regs_utils.Make_reg_class_tbl (T)

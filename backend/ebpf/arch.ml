[@@@ocaml.warning "+a-66-32"]

open! Int_replace_polymorphic_compare

let size_addr = 8

type addressing_mode = Iindexed of int

let equal_addressing_mode (Iindexed l) (Iindexed r) = Int.equal l r

let addressing_displacement_for_llvmize (Iindexed n) = n

let identity_addressing = Iindexed 0

let num_args_addressing (Iindexed _) = 1

let offset_addressing (Iindexed n) delta =
  let n = n + delta in
  if n < -0x8000 || n > 0x7FFF
  then Misc.fatal_errorf "Arch.offset_addressing: offset %d out of range" n;
  Iindexed n

let equal_addressing_mode_without_displ (Iindexed _) (Iindexed _) = true

let addressing_offset_in_bytes (_ : addressing_mode) (_ : addressing_mode)
    ~arg_offset_in_bytes:_ _ _ =
  None

let print_addressing printreg addr ppf arg =
  match addr with
  | Iindexed n ->
    let idx = if n <> 0 then Printf.sprintf " + %i" n else "" in
    Format.fprintf ppf "%a%s" printreg arg.(0) idx

type bswap_bitwidth =
  | Sixteen
  | Thirtytwo
  | Sixtyfour

type specific_operation = Ibswap of { bitwidth : bswap_bitwidth }

let int_of_bswap_bitwidth = function
  | Sixteen -> 16
  | Thirtytwo -> 32
  | Sixtyfour -> 64

let equal_specific_operation (Ibswap { bitwidth = l }) (Ibswap { bitwidth = r })
    =
  Int.equal (int_of_bswap_bitwidth l) (int_of_bswap_bitwidth r)

let isomorphic_specific_operation op1 op2 = equal_specific_operation op1 op2

let operation_is_pure (Ibswap _) = true

let operation_allocates (Ibswap _) = false

let strength_reduce_mul _mult = None

let fold_delta_into_specific_operation (Ibswap _) ~arg_is_folded_reg:_ ~delta:_
    =
  None

let specific_operation_name (Ibswap _) = "bswap"

let print_specific_operation printreg (Ibswap { bitwidth }) ppf arg =
  Format.fprintf ppf "bswap%i %a"
    (int_of_bswap_bitwidth bitwidth)
    printreg arg.(0)

let llvm_intrinsic_name (Ibswap _) = None

(* Sizes, endianness *)

let big_endian = false

let size_addr = 8

let size_int = 8

(* Floats are unsupported in eBPF. *)
let size_float = 8

(* Vectors are unsupported in eBPF. *)
let size_vec128 = 16

let size_vec256 = 32

let size_vec512 = 64

let ocaml_shifts_are_wrapping = true

let division_crashes_on_overflow = false

let allow_unaligned_access = false

(* The GC is unsupported in eBPF. *)
let frame_hot_regs = [||]

let command_line_options = []

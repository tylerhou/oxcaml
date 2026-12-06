[@@@ocaml.warning "+a-40-41-42"]

val command_line_options : (string * Arg.spec * string) list

type addressing_mode = Iindexed of int

val equal_addressing_mode : addressing_mode -> addressing_mode -> bool

val addressing_displacement_for_llvmize : addressing_mode -> int

val identity_addressing : addressing_mode

val num_args_addressing : addressing_mode -> int

val offset_addressing : addressing_mode -> int -> addressing_mode

val equal_addressing_mode_without_displ :
  addressing_mode -> addressing_mode -> bool

val addressing_offset_in_bytes :
  addressing_mode ->
  addressing_mode ->
  arg_offset_in_bytes:('a -> 'a -> int option) ->
  'a array ->
  'a array ->
  int option

type bswap_bitwidth =
  | Sixteen
  | Thirtytwo
  | Sixtyfour

type specific_operation = Ibswap of { bitwidth : bswap_bitwidth }

val equal_specific_operation : specific_operation -> specific_operation -> bool

val strength_reduce_mul : int -> specific_operation option

val fold_delta_into_specific_operation :
  specific_operation ->
  arg_is_folded_reg:bool array ->
  delta:int ->
  specific_operation option

val llvm_intrinsic_name : specific_operation -> string option

val big_endian : bool

val size_addr : int

val size_int : int

val size_float : int

val size_vec128 : int

val size_vec256 : int

val size_vec512 : int

val ocaml_shifts_are_wrapping : bool

val division_crashes_on_overflow : bool

val allow_unaligned_access : bool

val frame_hot_regs : int array

val print_addressing :
  (Format.formatter -> 'a -> unit) ->
  addressing_mode ->
  Format.formatter ->
  'a array ->
  unit

val specific_operation_name : specific_operation -> string

val print_specific_operation :
  (Format.formatter -> 'a -> unit) ->
  specific_operation ->
  Format.formatter ->
  'a array ->
  unit

val isomorphic_specific_operation :
  specific_operation -> specific_operation -> bool

val operation_is_pure : specific_operation -> bool

val operation_allocates : specific_operation -> bool

open Cfg_selectgen_target_intf

let is_immediate (op : Operation.integer_operation) n : is_immediate_result =
  match op with
  | Icomp _ ->
    Is_immediate
      (Int32.to_int Int32.min_int <= n && n <= Int32.to_int Int32.max_int)
  | Iadd | Isub | Imul | Imulh _ | Idiv _ | Imod _ | Iand | Ior | Ixor | Ilsl
  | Ilsr | Iasr | Inot | Iclz | Ictz | Ipopcnt ->
    Use_default

let is_immediate_test (_ : Operation.integer_comparison) (_ : int) :
    is_immediate_result =
  Use_default

let is_simple_expr (_ : Cmm.expression) : is_simple_expr_result = Use_default

let effects_of (_ : Cmm.expression) : effects_of_result = Use_default

let select_addressing (_ : Cmm.memory_chunk) (exp : Cmm.expression) :
    Arch.addressing_mode * Cmm.expression =
  Arch.identity_addressing, exp

let select_operation ~generic_select_condition:_ (_ : Cmm.operation)
    (_ : Cmm.expression list) (_ : Debuginfo.t) ~label_after:_ :
    select_operation_result =
  Use_default

let select_store ~is_assign:_ (_ : Arch.addressing_mode) (_ : Cmm.expression) :
    select_store_result =
  Use_default

let is_store_out_of_range (_ : Cmm.memory_chunk) ~byte_offset:_ :
    is_store_out_of_range_result =
  Within_range

let is_offset_out_of_range (_ : int) : is_store_out_of_range_result =
  Within_range

let insert_move_extcall_arg (_ : Cmm.exttype) (_ : Reg.t array)
    (_ : Reg.t array) : insert_move_extcall_arg_result =
  Use_default

let insert_op_debug (_ : Select_utils.environment) (_ : Sub_cfg.t)
    (_ : Operation.t) (_ : Debuginfo.t) (_ : Reg.t array) (_ : Reg.t array) :
    insert_op_debug_result =
  Use_default

let pseudoregs_for_operation (_ : Operation.t) (_ : Reg.t array)
    (_ : Reg.t array) : pseudoregs_for_operation_result =
  Misc.fatal_error
    "eBPF: Cfg_selection.pseudoregs_for_operation is not implemented"

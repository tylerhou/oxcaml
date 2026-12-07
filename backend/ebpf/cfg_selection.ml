open Cfg_selectgen_target_intf

let is_immediate (_ : Operation.integer_operation) (_ : int) :
    is_immediate_result =
  Misc.fatal_error "eBPF: Cfg_selection.is_immediate is not implemented"

let is_immediate_test (_ : Operation.integer_comparison) (_ : int) :
    is_immediate_result =
  Misc.fatal_error "eBPF: Cfg_selection.is_immediate_test is not implemented"

let is_simple_expr (_ : Cmm.expression) : is_simple_expr_result =
  Misc.fatal_error "eBPF: Cfg_selection.is_simple_expr is not implemented"

let effects_of (_ : Cmm.expression) : effects_of_result =
  Misc.fatal_error "eBPF: Cfg_selection.effects_of is not implemented"

let select_addressing (_ : Cmm.memory_chunk) (_ : Cmm.expression) :
    Arch.addressing_mode * Cmm.expression =
  Misc.fatal_error "eBPF: Cfg_selection.select_addressing is not implemented"

let select_operation ~generic_select_condition:_ (_ : Cmm.operation)
    (_ : Cmm.expression list) (_ : Debuginfo.t) ~label_after:_ :
    select_operation_result =
  Misc.fatal_error "eBPF: Cfg_selection.select_operation is not implemented"

let select_store ~is_assign:_ (_ : Arch.addressing_mode) (_ : Cmm.expression) :
    select_store_result =
  Misc.fatal_error "eBPF: Cfg_selection.select_store is not implemented"

let is_store_out_of_range (_ : Cmm.memory_chunk) ~byte_offset:_ :
    is_store_out_of_range_result =
  Misc.fatal_error
    "eBPF: Cfg_selection.is_store_out_of_range is not implemented"

let is_offset_out_of_range (_ : int) : is_store_out_of_range_result =
  Misc.fatal_error
    "eBPF: Cfg_selection.is_offset_out_of_range is not implemented"

let insert_move_extcall_arg (_ : Cmm.exttype) (_ : Reg.t array)
    (_ : Reg.t array) : insert_move_extcall_arg_result =
  Misc.fatal_error
    "eBPF: Cfg_selection.insert_move_extcall_arg is not implemented"

let insert_op_debug (_ : Select_utils.environment) (_ : Sub_cfg.t)
    (_ : Operation.t) (_ : Debuginfo.t) (_ : Reg.t array) (_ : Reg.t array) :
    insert_op_debug_result =
  Misc.fatal_error "eBPF: Cfg_selection.insert_op_debug is not implemented"

let pseudoregs_for_operation (_ : Operation.t) (_ : Reg.t array)
    (_ : Reg.t array) : pseudoregs_for_operation_result =
  Misc.fatal_error
    "eBPF: Cfg_selection.pseudoregs_for_operation is not implemented"

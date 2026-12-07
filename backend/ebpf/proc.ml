let phys_reg _ _ = Misc.fatal_error "eBPF: Proc.phys_reg is not implemented"

let precolored_regs () =
  Misc.fatal_error "eBPF: Proc.precolored_regs is not implemented"

let types_are_compatible _ _ =
  Misc.fatal_error "eBPF: Proc.types_are_compatible is not implemented"

let loc_arguments _ =
  Misc.fatal_error "eBPF: Proc.loc_arguments is not implemented"

let loc_results_call _ =
  Misc.fatal_error "eBPF: Proc.loc_results_call is not implemented"

let loc_parameters _ =
  Misc.fatal_error "eBPF: Proc.loc_parameters is not implemented"

let loc_results_return _ =
  Misc.fatal_error "eBPF: Proc.loc_results_return is not implemented"

let has_three_operand_float_ops () =
  Misc.fatal_error "eBPF: Proc.has_three_operand_float_ops is not implemented"

let loc_external_arguments _ =
  Misc.fatal_error "eBPF: Proc.loc_external_arguments is not implemented"

let loc_external_results _ =
  Misc.fatal_error "eBPF: Proc.loc_external_results is not implemented"

let loc_exn_bucket = Reg.dummy

let max_arguments_for_tailcalls = 0

let destroyed_at_raise () =
  Misc.fatal_error "eBPF: Proc.destroyed_at_raise is not implemented"

let destroyed_at_reloadretaddr = [||]

let destroyed_at_pushtrap = [||]

let destroyed_at_basic _ =
  Misc.fatal_error "eBPF: Proc.destroyed_at_basic is not implemented"

let destroyed_at_terminator _ =
  Misc.fatal_error "eBPF: Proc.destroyed_at_terminator is not implemented"

let is_destruction_point ~more_destruction_points:_ _ =
  Misc.fatal_error "eBPF: Proc.is_destruction_point is not implemented"

let initial_stack_offset ~num_stack_slots:_ ~contains_calls:_ =
  Misc.fatal_error "eBPF: Proc.initial_stack_offset is not implemented"

let trap_frame_size_in_bytes = 0

let frame_required ~fun_contains_calls:_ ~fun_num_stack_slots:_ =
  Misc.fatal_error "eBPF: Proc.frame_required is not implemented"

let frame_size ~stack_offset:_ ~contains_calls:_ ~num_stack_slots:_ =
  Misc.fatal_error "eBPF: Proc.frame_size is not implemented"

type slot_offset =
  | Bytes_relative_to_stack_pointer of int
  | Bytes_relative_to_domainstate_pointer of int
[@@ocaml.warning "-37"]

let slot_offset _ ~stack_class:_ ~stack_offset:_ ~fun_contains_calls:_
    ~fun_num_stack_slots:_ =
  Misc.fatal_error "eBPF: Proc.slot_offset is not implemented"

let prologue_required ~fun_contains_calls:_ ~fun_num_stack_slots:_ =
  Misc.fatal_error "eBPF: Proc.prologue_required is not implemented"

let stack_ptr_dwarf_register_number = 0

let domainstate_ptr_dwarf_register_number = 0

let assemble_file _ _ =
  Misc.fatal_error "eBPF: Proc.assemble_file is not implemented"

let set_pending_jit_run _ =
  Misc.fatal_error "eBPF: Proc.set_pending_jit_run is not implemented"

let clear_pending_jit_run () =
  Misc.fatal_error "eBPF: Proc.clear_pending_jit_run is not implemented"

let operation_supported _ =
  Misc.fatal_error "eBPF: Proc.operation_supported is not implemented"

let expression_supported _ =
  Misc.fatal_error "eBPF: Proc.expression_supported is not implemented"

let trap_size_in_bytes () =
  Misc.fatal_error "eBPF: Proc.trap_size_in_bytes is not implemented"

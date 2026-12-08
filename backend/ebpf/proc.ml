let hard_int_reg =
  Regs.registers Int64
  |> Array.map (fun phys_reg -> Reg.create_at_location Int (Reg phys_reg))

let phys_reg _ phys_reg = hard_int_reg.(Regs.index_in_class phys_reg)

let precolored_regs () = Reg.set_of_array hard_int_reg

let types_are_compatible _ _ = true

let loc_arguments _ =
  Misc.fatal_error "eBPF: Proc.loc_arguments is not implemented"

let loc_results_call _ =
  Misc.fatal_error "eBPF: Proc.loc_results_call is not implemented"

let nth_register what (regs : Regs.Phys_reg.t array) i =
  if i < Array.length regs
  then regs.(i)
  else
    Misc.fatal_errorf "eBPF: more than %d %s are unsupported"
      (Array.length regs) what

let argument_registers : Regs.Phys_reg.t array = [| R1; R2; R3; R4; R5 |]

let argument_register = nth_register "arguments" argument_registers

let loc_parameters arg =
  Array.mapi (fun i typ -> phys_reg typ (argument_register i)) arg

let result_registers : Regs.Phys_reg.t array = [| R0 |]

let result_register = nth_register "results" result_registers

let loc_results_return res =
  Array.mapi (fun i typ -> phys_reg typ (result_register i)) res

let has_three_operand_float_ops () =
  Misc.fatal_error "eBPF: Proc.has_three_operand_float_ops is not implemented"

let loc_external_arguments (args : Cmm.exttype list) =
  let arg i _ = [| phys_reg Cmm.Int (argument_register i) |] in
  Array.of_list (List.mapi arg args), 0, Cmm.Align_16

let loc_external_results res =
  Array.mapi (fun i typ -> phys_reg typ (result_register i)) res

let loc_exn_bucket = Reg.dummy

let max_arguments_for_tailcalls = 0

let destroyed_at_raise () =
  Misc.fatal_error "eBPF: Proc.destroyed_at_raise is not implemented"

let destroyed_at_reloadretaddr = [||]

let destroyed_at_pushtrap = [||]

let destroyed_at_basic _ = [||]

let destroyed_at_call =
  let regs : Regs.Phys_reg.t array = [| R0; R1; R2; R3; R4; R5 |] in
  Array.map (phys_reg Cmm.Int) regs

let destroyed_at_terminator (terminator : Cfg_intf.S.terminator) =
  match terminator with
  | Never ->
    Misc.fatal_error "eBPF: Proc.destroyed_at_terminator: unexpected Never"
  | Call _ | Call_no_return _ | Prim { op = External _; _ } | Invalid _ ->
    destroyed_at_call
  | Always _ | Parity_test _ | Truth_test _ | Float_test _ | Int_test _
  | Switch _ | Return | Raise _ | Tailcall_self _ | Tailcall_func _
  | Prim { op = Probe _; _ } ->
    [||]

let is_destruction_point ~more_destruction_points
    (terminator : Cfg_intf.S.terminator) =
  match terminator with
  | Never ->
    Misc.fatal_error "eBPF: Proc.is_destruction_point: unexpected Never"
  | Call _ | Call_no_return _ | Prim { op = External _; _ } | Invalid _ ->
    more_destruction_points
  | Always _ | Parity_test _ | Truth_test _ | Float_test _ | Int_test _
  | Switch _ | Return | Raise _ | Tailcall_self _ | Tailcall_func _
  | Prim { op = Probe _; _ } ->
    false

let initial_stack_offset ~num_stack_slots ~contains_calls:_ =
  Stack_class.Tbl.total_size_in_bytes num_stack_slots

(* Exceptions are unsupported in eBPF. *)
let trap_frame_size_in_bytes = 0

let frame_required ~fun_contains_calls:_ ~fun_num_stack_slots =
  Stack_class.Tbl.exists fun_num_stack_slots ~f:(fun _ num -> num > 0)

let frame_size ~stack_offset ~contains_calls ~num_stack_slots =
  stack_offset + initial_stack_offset ~num_stack_slots ~contains_calls

type slot_offset =
  | Bytes_relative_to_stack_pointer of int
  | Bytes_relative_to_domainstate_pointer of int
[@@ocaml.warning "-37"]

let slot_offset (loc : Reg.stack_location) ~stack_class ~stack_offset
    ~fun_contains_calls:_ ~fun_num_stack_slots =
  match loc with
  | Local n ->
    Bytes_relative_to_stack_pointer
      (stack_offset
      + Stack_class.Tbl.offset_in_bytes fun_num_stack_slots ~stack_class ~slot:n
      )
  | Incoming _ | Outgoing _ | Domainstate _ ->
    Misc.fatal_error "eBPF: only local stack slots are supported"

let prologue_required ~fun_contains_calls ~fun_num_stack_slots =
  fun_contains_calls || frame_required ~fun_contains_calls ~fun_num_stack_slots

let stack_ptr_dwarf_register_number = 0

let domainstate_ptr_dwarf_register_number = 0

let assemble_file _ _ = 0

let set_pending_jit_run _ =
  Misc.fatal_error "eBPF: Proc.set_pending_jit_run is not implemented"

let clear_pending_jit_run () =
  Misc.fatal_error "eBPF: Proc.clear_pending_jit_run is not implemented"

let operation_supported _ =
  Misc.fatal_error "eBPF: Proc.operation_supported is not implemented"

let expression_supported _ =
  Misc.fatal_error "eBPF: Proc.expression_supported is not implemented"

(* Exceptions are unsupported in eBPF. *)
let trap_size_in_bytes () = trap_frame_size_in_bytes

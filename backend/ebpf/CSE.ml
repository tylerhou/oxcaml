open! Int_replace_polymorphic_compare

let class_of_operation (op : Operation.t) :
    Cfg_cse_target_intf.class_of_operation_result =
  match op with
  | Specific (Ibswap _) -> Class Op_pure
  | Move | Spill | Reload | Floatop _ | Csel _ | Reinterpret_cast _
  | Static_cast _ | Const_int _ | Const_float32 _ | Const_float _
  | Const_symbol _ | Const_vec128 _ | Const_vec256 _ | Const_vec512 _
  | Const_mask _ | Stackoffset _ | Load _ | Store _ | Alloc _ | Intop _
  | Int128op _ | Intop_imm _ | Intop_atomic _ | Name_for_debugger _
  | Probe_is_enabled _ | Opaque | Pause | Begin_region | End_region | Poll
  | Dls_get | Tls_get | Domain_index ->
    Use_default

let is_cheap_operation (op : Operation.t) :
    Cfg_cse_target_intf.is_cheap_operation_result =
  Use_default

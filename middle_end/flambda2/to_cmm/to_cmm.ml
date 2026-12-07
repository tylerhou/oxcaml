(**************************************************************************)
(*                                                                        *)
(*                                 OCaml                                  *)
(*                                                                        *)
(*                        Guillaume Bury, OCamlPro                        *)
(*                                                                        *)
(*   Copyright 2019--2019 OCamlPro SAS                                    *)
(*                                                                        *)
(*   All rights reserved.  This file is distributed under the terms of    *)
(*   the GNU Lesser General Public License version 2.1, with the          *)
(*   special exception on linking described in the file LICENSE.          *)
(*                                                                        *)
(**************************************************************************)

module Env = To_cmm_env
module R = To_cmm_result

(* Notes:

   - an int64 on a 32-bit host is represented across two registers, hence most
   operations on them will actually need to call C primitive that can handle
   them.

   - int32 on 64 bits are represented as an int64 in the range of 32-bit
   integers. Thus we insert sign extensions after every operation on 32-bits
   integers that may have a result outside of the range. *)

module C = struct
  include Cmm_helpers
  include To_cmm_shared
end

(* Get constant definitions from Cmmgen_state. (The To_cmm translation uses
   functions from Cmm_helpers which populate some mutable state in
   Cmmgen_state.) *)

let flush_cmm_helpers_state res =
  let aux name cst (res, acc) =
    match (cst : Cmmgen_state.constant) with
    | Const_table (global, l) ->
      let res, sym = R.raw_symbol res ~global name in
      res, C.cdata (C.define_symbol sym @ l) :: acc
  in
  (* reset the structured constants, just in case *)
  Cmmgen_state.clear_local_structured_constants ();
  match Cmmgen_state.get_and_clear_data_items () with
  | [] ->
    let cst_map = Cmmgen_state.get_and_clear_constants () in
    Misc.Stdlib.String.Map.fold aux cst_map (res, [])
  | _ ->
    Misc.fatal_errorf
      "There shouldn't be any data items in Cmmgen_state during Flambda 2 to \
       Cmm translation"

(* Note about the root (module block) symbol: it does not need any particular
   treatment. Specifically concerning its treatment as a GC root, it's like any
   other statically allocated symbol: if it has an associated computation, then
   it will already be included in the list of GC roots; otherwise it does not
   *have* to be a root. *)

let classify (expr : Cmm.expression) =
  match expr with
  | Cconst_symbol (sym, _) -> `Symbol sym
  | Cexit (label, args, traps) -> `Exit (label, args, traps)
  | Cconst_int _ | Cconst_natint _ | Cconst_float32 _ | Cconst_float _
  | Cconst_vec128 _ | Cconst_vec256 _ | Cconst_vec512 _ | Cconst_mask _ | Cvar _
  | Clet _ | Cphantom_let _ | Cname_for_debugger _ | Ctuple _ | Cop _
  | Csequence _ | Cifthenelse _ | Cswitch _ | Ccatch _ | Cinvalid _ ->
    `Other

let rec iter_symbols f expr =
  match classify expr with
  | `Symbol sym -> f sym
  | `Exit _ | `Other -> Cmm.iter_shallow (iter_symbols f) expr

let classify_data_item (item : Cmm.data_item) =
  match item with
  | Cdefine_symbol sym -> `Defines sym
  | Csymbol_address sym | Csymbol_offset (sym, _) -> `Refers_to sym
  | Cint8 _ | Cint16 _ | Cint32 _ | Cint _ | Csingle _ | Cdouble _ | Cvec128 _
  | Cvec256 _ | Cvec512 _ | Cstring _ | Cskip _ | Calign _ | Csection _ ->
    `Other

let check_no_omitted_references ~omitted phrases =
  let check ~from (sym : Cmm.symbol) =
    if Misc.Stdlib.String.Set.mem sym.sym_name omitted
    then
      Misc.fatal_errorf
        "-freestanding: %s refers to %s, which is a module block or closure \
         and is not emitted"
        from sym.sym_name
  in
  List.iter
    (fun (phrase : Cmm.phrase) ->
      match phrase with
      | Cfunction { fun_name; fun_body; _ } ->
        iter_symbols (check ~from:fun_name.sym_name) fun_body
      | Cdata items ->
        let from =
          List.find_map
            (fun item ->
              match classify_data_item item with
              | `Defines (sym : Cmm.symbol) -> Some sym.sym_name
              | `Refers_to _ | `Other -> None)
            items
          |> Option.value ~default:"anonymous data"
        in
        List.iter
          (fun item ->
            match classify_data_item item with
            | `Refers_to sym -> check ~from sym
            | `Defines _ | `Other -> ())
          items)
    phrases

let is_symbol expr =
  match classify expr with `Symbol _ -> true | `Exit _ | `Other -> false

let check_freestanding_init ~return_cont ~body =
  match classify body with
  | `Exit (Cmm.Lbl lbl, args, [])
    when Static_label.equal lbl return_cont && List.for_all is_symbol args ->
    ()
  | `Exit ((Cmm.Lbl _ | Return_lbl), _, _) | `Symbol _ | `Other ->
    Misc.fatal_error
      "-freestanding: module initialisation must not run any code"

let unit0 ~offsets ~all_code ~reachable_names flambda_unit =
  (* If someone wants to add 32-bit support in the future there will be a
     (merged) PR on oxcaml/oxcaml which can be used as a guide:
     https://github.com/oxcaml/oxcaml/pull/685 *)
  if Target_system.is_32_bit ()
  then
    Misc.fatal_error
      "Flambda 2 to Cmm conversion does not support 32-bit targets";
  let dummy_k = Continuation.create () in
  (* The dummy continuation is passed here since we're going to manually arrange
     that the return continuation turns into "return unit". (Module initialisers
     return the unit value). *)
  let env =
    Env.create offsets all_code ~return_continuation:dummy_k
      ~return_continuation_arity:[] ~trans_prim:To_cmm_primitive.trans_prim
      ~exn_continuation:(Flambda_unit.exn_continuation flambda_unit)
  in
  let ret_var = Variable.create "*ret*" Flambda_kind.value in
  let ret_var_duid = Flambda_debug_uid.none in
  let _env, return_cont_params =
    (* The environment is dropped because the handler for the dummy continuation
       (which just returns unit) doesn't use any of the parameters. *)
    C.continuation_bound_parameters env
      (Bound_parameters.create
         [ Bound_parameter.create ret_var Flambda_kind.With_subkind.any_value
             ret_var_duid ])
  in
  let return_cont, env =
    Env.add_jump_cont env
      (Flambda_unit.return_continuation flambda_unit)
      ~param_types:(List.map snd return_cont_params)
  in
  let r =
    R.create ~reachable_names
      ~module_symbol:(Flambda_unit.module_symbol flambda_unit)
  in
  let body, body_free_vars, body_symbol_inits, res =
    To_cmm_expr.expr env r (Flambda_unit.body flambda_unit)
  in
  if not (To_cmm_env.Symbol_inits.is_empty body_symbol_inits)
  then
    Misc.fatal_errorf
      "Did not find where to place the following symbol initializations: %a"
      To_cmm_env.Symbol_inits.print body_symbol_inits;
  if not (Backend_var.Set.is_empty body_free_vars)
  then
    Misc.fatal_errorf
      "Unbound free_vars in module init code when translating to cmm: %a"
      Backend_var.Set.print body_free_vars;
  (* CR mshinwell: This should at least be given a source file location. *)
  let dbg = Debuginfo.none in
  let init_body = body in
  let body =
    let unit_value = C.targetint ~dbg (Targetint_32_64.one Sixty_four) in
    C.create_ccatch ~rec_flag:false ~body
      ~handlers:
        [ C.handler ~dbg return_cont
            (C.remove_skipped_params return_cont_params)
            unit_value false ]
  in
  let body =
    if !Clflags.afl_instrument
    then Afl_instrument.instrument_initialiser body (fun () -> dbg)
    else body
  in
  let entry_name = Cmm_helpers.entry_symbol_name () in
  let res, entry_sym = R.raw_symbol res ~global:Global entry_name in
  let entry =
    let fun_codegen =
      let fun_codegen = [Cmm.Reduce_code_size; Cmm.Use_linscan_regalloc] in
      if Flambda_features.backend_cse_at_toplevel ()
      then fun_codegen
      else Cmm.No_CSE :: fun_codegen
    in
    C.cfunction
      (C.fundecl entry_sym [] body fun_codegen dbg Default_poll Cmm.typ_val)
  in
  let { R.data_items; gc_roots; functions } = R.to_cmm res in
  let _res, cmm_helpers_data = flush_cmm_helpers_state res in
  if !Oxcaml_flags.freestanding
  then (
    check_freestanding_init ~return_cont ~body:init_body;
    let omitted =
      R.omitted_symbols res |> Symbol.Set.elements
      |> List.map (fun sym -> (R.symbol res sym).sym_name)
      |> Misc.Stdlib.String.Set.of_list
    in
    let phrases = data_items @ cmm_helpers_data @ functions in
    check_no_omitted_references ~omitted phrases;
    phrases)
  else
    let gc_root_data = C.gc_root_table gc_roots in
    (gc_root_data :: data_items) @ cmm_helpers_data @ functions @ [entry]

let unit ~offsets ~all_code ~reachable_names flambda_unit =
  Profile.record_call "flambda_to_cmm" (fun () ->
      unit0 ~offsets ~all_code ~reachable_names flambda_unit)

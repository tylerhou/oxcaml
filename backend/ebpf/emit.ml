module D = Asm_targets.Asm_directives
module L = Asm_targets.Asm_label
module S = Asm_targets.Asm_symbol

let unsupported what = Misc.fatal_errorf "eBPF: %s is unsupported" what

let ins fmt =
  Printf.ksprintf (fun s -> Emitaux.emit_string ("\t" ^ s ^ "\n")) fmt

let reg (r : Reg.t) =
  match r.loc with
  | Reg p -> Regs.Phys_reg.name p
  | Stack _ | Unknown ->
    Misc.fatal_errorf "eBPF emit: %a is not in a register" Printreg.reg r

let operand (f : Linear.fundecl) (r : Reg.t) =
  match r.loc with
  | Reg p -> Regs.Phys_reg.name p
  | Stack loc -> (
    match
      Proc.slot_offset loc
        ~stack_class:(Stack_class.of_machtype r.typ)
        ~stack_offset:0 ~fun_contains_calls:f.fun_contains_calls
        ~fun_num_stack_slots:f.fun_num_stack_slots
    with
    | Bytes_relative_to_stack_pointer n ->
      let frame_size =
        Proc.frame_size ~stack_offset:0 ~contains_calls:f.fun_contains_calls
          ~num_stack_slots:f.fun_num_stack_slots
      in
      Printf.sprintf "*(u64 *)(r10 - %d)" (frame_size - n)
    | Bytes_relative_to_domainstate_pointer _ ->
      Misc.fatal_error "eBPF emit: no domain state")
  | Unknown -> Misc.fatal_errorf "eBPF emit: %a has no location" Printreg.reg r

let symbol_name (s : Cmm.symbol) =
  let visibility : S.visibility =
    match s.sym_global with Global -> Global | Local -> Local
  in
  S.encode (S.create ~visibility s.sym_name)

let mem (Arch.Iindexed n) base = Printf.sprintf "*(u64 *)(%s + %d)" base n

let emit_binop (i : Linear.instruction) op =
  let res = reg i.res.(0) and arg0 = reg i.arg.(0) and arg1 = reg i.arg.(1) in
  if String.equal res arg0
  then ins "%s %s= %s" res op arg1
  else if String.equal res arg1
  then ins "%s %s= %s" res op arg0
  else (
    ins "%s = %s" res arg0;
    ins "%s %s= %s" res op arg1)

let label lbl = L.encode (L.create_int Text (Label.to_int lbl))

let comparison : Operation.integer_comparison -> string = function
  | Ceq -> "=="
  | Cne -> "!="
  | Clt -> "s<"
  | Cgt -> "s>"
  | Cle -> "s<="
  | Cge -> "s>="
  | Cult -> "<"
  | Cugt -> ">"
  | Cule -> "<="
  | Cuge -> ">="

let emit_condbranch (i : Linear.instruction) (test : Operation.test) lbl =
  let arg0 = reg i.arg.(0) in
  match test with
  | Itruetest -> ins "if %s != 0 goto %s" arg0 (label lbl)
  | Ifalsetest -> ins "if %s == 0 goto %s" arg0 (label lbl)
  | Iinttest cmp ->
    ins "if %s %s %s goto %s" arg0 (comparison cmp) (reg i.arg.(1)) (label lbl)
  | Iinttest_imm (cmp, n) ->
    ins "if %s %s %d goto %s" arg0 (comparison cmp) n (label lbl)
  | Ioddtest -> ins "if %s & 1 goto %s" arg0 (label lbl)
  | Ieventest ->
    let skip = L.create Text in
    ins "if %s & 1 goto %s" arg0 (L.encode skip);
    ins "goto %s" (label lbl);
    D.define_label skip
  | Ifloattest _ -> unsupported "this test"

let emit_comp (i : Linear.instruction) cmp rhs =
  let res = reg i.res.(0) in
  let set = L.create Text and finish = L.create Text in
  ins "if %s %s %s goto %s" (reg i.arg.(0)) (comparison cmp) rhs (L.encode set);
  ins "%s = 0" res;
  ins "goto %s" (L.encode finish);
  D.define_label set;
  ins "%s = 1" res;
  D.define_label finish

let emit_shift_imm (i : Linear.instruction) op n =
  let res = reg i.res.(0) and arg0 = reg i.arg.(0) in
  if not (String.equal res arg0) then ins "%s = %s" res arg0;
  ins "%s %s= %d" res op n

let emit_instr f (i : Linear.instruction) =
  match[@warning "-fragile-match"] i.desc with
  | Lprologue | Lepilogue_open | Lepilogue_close | Lreloadretaddr | Lend -> ()
  | Lreturn -> ins "exit"
  | Lop (Move | Spill | Reload) -> (
    match i.res.(0).loc, i.arg.(0).loc with
    | Stack _, Stack _ -> unsupported "a move between stack slots"
    | _ -> ins "%s = %s" (operand f i.res.(0)) (operand f i.arg.(0)))
  | Lop (Const_int n) ->
    let fits_in_int32 =
      Nativeint.compare n (Nativeint.of_int32 Int32.min_int) >= 0
      && Nativeint.compare n (Nativeint.of_int32 Int32.max_int) <= 0
    in
    if fits_in_int32
    then ins "%s = %nd" (reg i.res.(0)) n
    else ins "%s = %nd ll" (reg i.res.(0)) n
  | Lop (Const_symbol s) -> ins "%s = %s ll" (reg i.res.(0)) (symbol_name s)
  | Lop (Load { memory_chunk = Word_int | Word_val; addressing_mode; _ }) ->
    ins "%s = %s" (reg i.res.(0)) (mem addressing_mode (reg i.arg.(0)))
  | Lop (Store ((Word_int | Word_val), addressing_mode, _)) ->
    ins "%s = %s" (mem addressing_mode (reg i.arg.(1))) (reg i.arg.(0))
  | Lop (Intop Iadd) -> emit_binop i "+"
  | Lop (Intop Imul) -> emit_binop i "*"
  | Lop (Intop (Icomp cmp)) -> emit_comp i cmp (reg i.arg.(1))
  | Lop (Intop_imm (Icomp cmp, n)) -> emit_comp i cmp (Int.to_string n)
  | Lop (Intop_imm (Ilsl, n)) -> emit_shift_imm i "<<" n
  | Lop (Intop_imm (Iasr, n)) -> emit_shift_imm i "s>>" n
  | Lcall_op (Lextcall { func; _ }) -> (
    match Ebpf_helpers.id func with
    | Some id -> ins "call %d" id
    | None -> unsupported ("calling " ^ func ^ ", which is not a BPF helper,"))
  | Llabel_for_jump_target lbl | Llabel_for_dwarf lbl ->
    D.define_label (L.create_int Text (Label.to_int lbl))
  | Lbranch lbl -> ins "goto %s" (label lbl)
  | Lcondbranch (test, lbl) -> emit_condbranch i test lbl
  | Lcondbranch3 (lbl0, lbl1, lbl2) ->
    let arg0 = reg i.arg.(0) in
    Option.iter (fun l -> ins "if %s < 1 goto %s" arg0 (label l)) lbl0;
    Option.iter (fun l -> ins "if %s == 1 goto %s" arg0 (label l)) lbl1;
    Option.iter (fun l -> ins "if %s > 1 goto %s" arg0 (label l)) lbl2
  | Lswitch lbls ->
    Array.iteri
      (fun j l -> ins "if %s == %d goto %s" (reg i.arg.(0)) j (label l))
      lbls
  | _ -> unsupported "this instruction"

let rec emit_all f (i : Linear.instruction) =
  emit_instr f i;
  match[@warning "-fragile-match"] i.desc with
  | Lend -> ()
  | _ -> emit_all f i.next

let fundecl (fundecl : Linear.fundecl) =
  let fun_sym = S.create_global fundecl.fun_name in
  (match fundecl.fun_ebpf_program with
  | Some section ->
    D.switch_to_section_raw ~names:[section] ~flags:(Some "ax")
      ~args:["@progbits"] ~is_delayed:false;
    D.unsafe_set_internal_section_ref Text
  | None -> D.text ());
  D.global fun_sym;
  D.type_symbol ~ty:Function fun_sym;
  D.define_symbol_label ~section:Text fun_sym;
  emit_all fundecl fundecl.fun_body;
  D.size fun_sym

let emit_data_item_actions : Emitaux.emit_data_item_actions =
  { global_maybe_protected = D.global;
    symbol_defined = (fun _ -> ());
    symbol_used = (fun _ -> ())
  }

let data l =
  D.data ();
  D.align ~fill:Zero ~bytes:8;
  List.iter (Emitaux.emit_data_item emit_data_item_actions) l

let begin_assembly (_ : (module Compiler_owee.Unix_intf.S)) =
  L.initialize ~new_label:(fun () -> Cmm.new_label () |> Label.to_int);
  let line = Buffer.create 200 in
  D.initialize ~big_endian:Arch.big_endian
    ~emit_assembly_comments:!Oxcaml_flags.dasm_comments ~emit:(fun d ->
      Buffer.clear line;
      (match[@warning "-fragile-match"] d with
      | Align { bytes; fill = _ } ->
        Printf.bprintf line "\t.p2align\t%d" (Misc.log2 bytes)
      | _ -> D.Directive.print line d);
      Buffer.add_string line "\n";
      Emitaux.emit_buffer line)

let end_assembly () =
  match !Lambda.ebpf_license with
  | None -> ()
  | Some license ->
    D.switch_to_section_raw ~names:["license"] ~flags:(Some "aw")
      ~args:["@progbits"] ~is_delayed:false;
    D.string (license ^ "\000")

let register_expect_asm_callback (_ : string -> unit) = ()

let expect_asm_whole_function = ref false

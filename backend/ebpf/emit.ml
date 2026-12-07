let fundecl (_ : Linear.fundecl) = ()

let data (_ : Cmm.data_item list) = ()

let begin_assembly (_ : (module Compiler_owee.Unix_intf.S)) = ()

let end_assembly () = ()

let register_expect_asm_callback (_ : string -> unit) = ()

let expect_asm_whole_function = ref false

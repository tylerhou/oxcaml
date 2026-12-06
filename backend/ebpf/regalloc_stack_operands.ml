[@@@ocaml.warning "+a-40-41-42"]

open! Int_replace_polymorphic_compare [@@ocaml.warning "-66"]
open! Regalloc_utils

let basic (_ : spilled_map) (_ : Cfg.basic Cfg.instruction) =
  May_still_have_spilled_registers

let terminator (_ : spilled_map) (_ : Cfg.terminator Cfg.instruction) =
  May_still_have_spilled_registers

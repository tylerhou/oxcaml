(* TEST
 flambda2;
 native;
*)

external box : int64_u -> int64 = "%box_int64"
external unbox : int64 -> int64_u = "%unbox_int64"

type counter = { mutable hits : int }

type total = { mutable sum : int64_u }

type colour = Red | Green

type last = { mutable colour : colour }

module Storage = struct
  let counter = { hits = 0 }

  let total = { sum = #0L }

  let last = { colour = Red }

  let limit = 10
end [@@static]

let[@inline never] record n =
  Storage.counter.hits <- Storage.counter.hits + 1;
  Storage.total.sum
    <- unbox (Int64.add (box Storage.total.sum) (Int64.of_int n));
  Storage.last.colour <- (if n mod 2 = 0 then Green else Red)

let () =
  for i = 1 to 100 do
    record i;
    ignore (Sys.opaque_identity (List.init i Fun.id));
    if i mod 10 = 0 then Gc.full_major ()
  done;
  Printf.printf "hits = %d\n" Storage.counter.hits;
  Printf.printf "sum = %Ld\n" (box Storage.total.sum);
  Printf.printf "last = %s\n"
    (match Storage.last.colour with Red -> "Red" | Green -> "Green");
  Printf.printf "limit = %d\n" Storage.limit

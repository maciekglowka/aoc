#load "str.cma"

let read_lines file_name =
  In_channel.with_open_text file_name In_channel.input_lines

let buttons_re = Str.regexp {re|(\(\([0-9]+,?\)+\))|re}
let joltage_re = Str.regexp {re|{\(\([0-9]+,?\)+\)}|re}

let parse_num_seq s =
  let s = String.split_on_char ',' s in
  List.map (fun a -> int_of_string a) s

let button_arr s size =
  let n = parse_num_seq s in
  Array.init size (fun i -> if List.mem i n then 1 else 0)

let rec parse_buttons line size i acc =
  try
    let _ = Str.search_forward buttons_re line i in
    let e = Str.match_end () in
    let s = Str.matched_group 1 line in
    let s = button_arr s size in
    parse_buttons line size e (s :: acc)
  with Not_found -> acc

let parse_joltage line =
  let _ = Str.search_forward joltage_re line 0 in
  let s = Str.matched_group 1 line in
  Array.of_list (parse_num_seq s)

let parse_line line =
  let joltage = parse_joltage line in
  let size = Array.length joltage in
  let buttons = parse_buttons line size 0 [] in
  (joltage, buttons)

let rec parse_input lines =
  match lines with [] -> [] | h :: t -> parse_line h :: parse_input t

let input = parse_input (read_lines "../input/010.txt")
let add a b = Array.map2 (fun a b -> a + b) a b
let sub a b = Array.map2 (fun a b -> a - b) a b
let mul s a = Array.map (fun a -> s * a) a
(* let check a b = Array.exists (fun a -> a < 0) (sub b a) *)
(* let dist a b = Array.fold_left (fun acc a -> acc + (a * a)) 0 (sub a b) *)

(* let priority a target = *)
(* Array.fold_left ( + ) 0 (Array.mapi (fun i a -> a * target.(i)) a) *)

let max_dim a target =
  let used = List.filteri (fun i _ -> a.(i) = 1) (Array.to_list target) in
  List.fold_left (fun acc a -> min acc a) Int.max_int used

let min_dim a buttons target =
  let exclusive =
    List.filteri
      (fun i _ ->
        a.(i) = 1 && 1 = List.fold_left (fun acc b -> acc + b.(i)) 0 buttons)
      (Array.to_list target)
  in
  List.fold_left (fun acc a -> max acc a) 0 exclusive

(* let dead_end buttons target = *)
(* let not_existing = *)
(* List.filteri *)
(* (fun i _ -> not (List.exists (fun b -> b.(i) = 1) buttons)) *)
(* (Array.to_list target) *)
(* in *)
(* let () = List.iter (Printf.printf "% d") not_existing in *)
(* let () = Printf.printf "\n" in *)
(* List.fold_left ( + ) 0 not_existing > 0 *)

let dead_end buttons target =
  let buttons =
    List.map
      (fun b ->
        let ma = max_dim b target in
        mul ma b)
      buttons
  in
  let summed =
    List.fold_left
      (fun acc a -> add acc a)
      (Array.make (Array.length target) 0)
      buttons
  in
  Array.exists2 (fun a b -> a > b) target summed

(* let () = *)
(* Printf.printf "%B\n" *)
(* (dead_end [ [| 1; 1; 0 |]; [| 0; 1; 1 |]; [| 1; 1; 1 |] ] [| 2; 3; 1 |]) *)

(* let () = *)
(* Printf.printf "%B\n" *)
(* (dead_end *)
(* [ [| 0; 0; 0; 1; 0; 0; 0; 0; 0; 1 |] ] *)
(* [| 245; 0; 0; 35; 0; 226; 218; 53; 40; 19 |]) *)

let print_arr a =
  let () = Array.iter (Printf.printf "%d, ") a in
  Printf.printf "\n"

let rec solve_step buttons target acc dep =
  (* let () = Printf.printf "Dep: %d\n" dep in *)
  (* let () = print_arr target in *)
  (* let () = *)
  (* if List.length buttons < 3 then *)
  (* Printf.printf "Len: %d\n" (List.length buttons) *)
  (* else () *)
  (* in *)
  if dead_end buttons target then
    (* let () = Printf.printf "Dead end\n" in *)
    (* let () = Printf.printf "Len: %d\n" (List.length buttons) in *)
    Int.max_int
  else
    match buttons with
    | [] ->
        let () = Printf.printf "Solved: %d\n" acc in
        acc
    | _ -> (
        let dim b = max_dim b target - min_dim b buttons target in
        let buttons = List.sort (fun a b -> dim a - dim b) buttons in
        (* let () = print_arr (List.hd buttons) in *)
        let bt = List.hd buttons in
        let other = List.tl buttons in

        (* let () = print_arr target in *)
        (* let () = print_arr bt in *)
        let mi = min_dim bt buttons target in
        let ma = max_dim bt target in
        (* let () = Printf.printf "%d %d\n" mi ma in *)
        match ma - mi with
        | x when x < 0 -> Int.max_int
        | _ ->
            (* let () = Printf.printf "%d %d\n" mi ma in *)
            let range = List.init (ma - mi + 1) (fun a -> a + mi) in
            (* let () = List.iter (Printf.printf "    %d\n") range in *)
            let counts =
              List.map
                (fun i ->
                  let () = if dep = 0 then Printf.printf "%d\n" i else () in
                  let () = if dep = 1 then Printf.printf "--%d\n" i else () in
                  let cur = mul i bt in
                  let next_target = sub target cur in
                  solve_step other next_target (acc + i) (dep + 1))
                (* let () = print_arr next_target in *)
                range
            in
            List.fold_left (fun acc a -> min a acc) Int.max_int counts)

let solve_single input =
  let joltage = fst input in
  let buttons = snd input in
  solve_step buttons joltage 0 0

let t = Sys.time ()
let s = solve_single (List.nth input 6)
let () = Printf.printf "T: %fs\n" (Sys.time () -. t)
let () = Printf.printf "%d\n" s

(* let rec solve input = *)
(* match input with [] -> 0 | h :: t -> solve_single h + solve t *)

let rec solve input =
  match input with [] -> 0 | h :: t -> solve_single h + solve t

(* let () = *)
(* for i = 0 to 6 do *)
(* Printf.printf "%d\n" (solve_single (List.nth input i)) *)
(* done *)

(* let () = Printf.printf "%d\n" (solve input) *)

type coord = { x : int; y : int; z : int }

let file = In_channel.open_text "../input/008_test.txt"

let parse_line line =
  let parts = String.split_on_char ',' line in
  let x = int_of_string (List.hd parts) in
  let y = int_of_string (List.nth parts 1) in
  let z = int_of_string (List.nth parts 2) in
  { x; y; z }

let rec parse file acc =
  match In_channel.input_line file with
  | None -> acc
  | Some l -> parse_line l :: parse file acc

let input = parse file []

let dist a b =
  if a = b then None
  else
    let dx = Float.of_int ((b.x - a.x) * (b.x - a.x)) in
    let dy = Float.of_int ((b.y - a.y) * (b.y - a.y)) in
    let dz = Float.of_int ((b.z - a.z) * (b.z - a.z)) in
    Some (Float.to_int (Float.cbrt (dx +. dy +. dz)))

let all_dists coords =
  let coord_dists coord =
    List.filter_map
      (fun b ->
        match dist coord b with None -> None | Some d -> Some (d, (coord, b)))
      coords
  in
  let dists = List.map coord_dists coords in
  List.flatten dists

let dists = all_dists input
let dists = List.sort (fun a b -> fst a - fst b) dists
let () = List.iter (fun d -> Printf.printf "%d\n" (fst d)) dists

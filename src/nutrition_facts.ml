type nutrient =
  | Calories
  | Total_fat
  | Saturated_fat
  | Trans_fat
  | Cholesterol
  | Sodium
  | Total_carbohydrate
  | Dietary_fiber
  | Total_sugars
  | Added_sugars
  | Protein
  | Vitamin_d
  | Calcium
  | Iron
  | Potassium

let all =
  [ Calories; Total_fat; Saturated_fat; Trans_fat; Cholesterol; Sodium;
    Total_carbohydrate; Dietary_fiber; Total_sugars; Added_sugars; Protein;
    Vitamin_d; Calcium; Iron; Potassium ]

let name = function
  | Calories -> "Calories"
  | Total_fat -> "Total Fat"
  | Saturated_fat -> "Saturated Fat"
  | Trans_fat -> "Trans Fat"
  | Cholesterol -> "Cholesterol"
  | Sodium -> "Sodium"
  | Total_carbohydrate -> "Total Carbohydrate"
  | Dietary_fiber -> "Dietary Fiber"
  | Total_sugars -> "Total Sugars"
  | Added_sugars -> "Added Sugars"
  | Protein -> "Protein"
  | Vitamin_d -> "Vitamin D"
  | Calcium -> "Calcium"
  | Iron -> "Iron"
  | Potassium -> "Potassium"

let unit_ = function
  | Calories -> ""
  | Total_fat | Saturated_fat | Trans_fat | Total_carbohydrate | Dietary_fiber
  | Total_sugars | Added_sugars | Protein -> "g"
  | Cholesterol | Sodium | Calcium | Iron | Potassium -> "mg"
  | Vitamin_d -> "mcg"

let daily_value = function
  | Calories | Trans_fat | Total_sugars -> None
  | Total_fat -> Some 78.
  | Saturated_fat -> Some 20.
  | Cholesterol -> Some 300.
  | Sodium -> Some 2300.
  | Total_carbohydrate -> Some 275.
  | Dietary_fiber -> Some 28.
  | Added_sugars -> Some 50.
  | Protein -> Some 50.
  | Vitamin_d -> Some 20.
  | Calcium -> Some 1300.
  | Iron -> Some 18.
  | Potassium -> Some 4700.

type declared = Amount of float | Less_than of float

let check x =
  if not (x >= 0. && x < infinity) then
    invalid_arg "Nutrition_facts: amount must be finite and not negative"

(* Nearest multiple of [num/den], halves up. A fraction keeps the result exact
   for the steps 0.1 and 0.5. The tiny nudge repairs products such as
   1.15 *. 10. that fall just below a half. *)
let nearest (num, den) x =
  floor ((x *. den /. num) +. 0.5 +. 1e-9) *. num /. den

(* The rules of one nutrient, as bands [(from, declare)] in ascending order.
   An amount belongs to the last band whose [from] it reaches. *)
type rule = Zero | Word of float | Step of (float * float)

let bands = function
  | Calories -> [ (0., Zero); (5., Step (5., 1.)); (50., Step (10., 1.)) ]
  | Total_fat | Saturated_fat | Trans_fat ->
    [ (0., Zero); (0.5, Step (1., 2.)); (5., Step (1., 1.)) ]
  | Cholesterol -> [ (0., Zero); (2., Word 5.); (5., Step (5., 1.)) ]
  | Sodium -> [ (0., Zero); (5., Step (5., 1.)); (140., Step (10., 1.)) ]
  | Total_carbohydrate | Dietary_fiber | Total_sugars | Added_sugars | Protein
    -> [ (0., Zero); (0.5, Word 1.); (1., Step (1., 1.)) ]
  | Vitamin_d | Iron -> [ (0., Step (1., 10.)) ]
  | Calcium | Potassium -> [ (0., Step (10., 1.)) ]

let round n x =
  check x;
  let rec pick current = function
    | (from, rule) :: rest when x >= from -> pick rule rest
    | _ -> current
  in
  match pick Zero (bands n) with
  | Zero -> Amount 0.
  | Word w -> Less_than w
  | Step s -> Amount (nearest s x)

let number x =
  if Float.is_integer x then Printf.sprintf "%.0f" x
  else Printf.sprintf "%.1f" x

let to_string n = function
  | Amount x -> number x ^ unit_ n
  | Less_than x -> "less than " ^ number x ^ unit_ n

let percent n x =
  check x;
  match daily_value n with
  | None -> None
  | Some dv ->
    let p = x /. dv *. 100. in
    let step =
      match n with
      | Vitamin_d | Calcium | Iron | Potassium ->
        if p <= 10. then 2. else if p <= 50. then 5. else 10.
      | _ -> 1.
    in
    Some (int_of_float (nearest (step, 1.) p))

let range n d =
  (* Walk the bands and join the pieces that are declared as [d]. *)
  let rec pieces = function
    | [] -> []
    | (from, rule) :: rest ->
      let until = match rest with (next, _) :: _ -> next | [] -> infinity in
      let here =
        match rule, d with
        | Zero, Amount 0. -> Some (from, until)
        | Word w, Less_than v when w = v -> Some (from, until)
        | Step ((num, den) as s), Amount v
          when v >= 0. && v < infinity && Float.abs (nearest s v -. v) < 1e-9 ->
          let half = num /. den /. 2. in
          let lo = Float.max from (v -. half)
          and hi = Float.min until (v +. half) in
          if lo < hi then Some (lo, hi) else None
        | _ -> None
      in
      (match here with Some p -> p :: pieces rest | None -> pieces rest)
  in
  match pieces (bands n) with
  | [] -> None
  | (lo, hi) :: rest ->
    Some (lo, List.fold_left (fun hi (_, h) -> Float.max hi h) hi rest)

type panel = {
  servings : string;
  serving_size : string;
  amounts : (nutrient * float) list;
}

let scale k p =
  check k;
  { p with amounts = List.map (fun (n, x) -> (n, x *. k)) p.amounts }

let indent = function
  | Saturated_fat | Trans_fat | Dietary_fiber | Total_sugars -> "  "
  | Added_sugars -> "    "
  | _ -> ""

let width = 40

let pp ppf p =
  let rule c = Format.fprintf ppf "%s@," (String.make width c) in
  let row left right =
    if right = "" then Format.fprintf ppf "%s@," left
    else
      let gap = max 1 (width - String.length left - String.length right) in
      Format.fprintf ppf "%s%s%s@," left (String.make gap ' ') right
  in
  Format.fprintf ppf "@[<v>Nutrition Facts@,%s servings per container@,"
    p.servings;
  row "Serving size" p.serving_size;
  rule '=';
  List.iter
    (fun n ->
      match List.assoc_opt n p.amounts with
      | None -> ()
      | Some x ->
        let shown = to_string n (round n x) in
        if n = Calories then begin
          row "Calories" shown;
          rule '-';
          row "" "% Daily Value*"
        end
        else
          let left =
            if n = Added_sugars then "Includes " ^ shown ^ " Added Sugars"
            else name n ^ " " ^ shown
          in
          (* A protein percentage needs a quality-corrected amount. *)
          let right =
            match n, percent n x with
            | Protein, _ | _, None -> ""
            | _, Some v -> string_of_int v ^ "%"
          in
          if n = Vitamin_d then rule '-';
          row (indent n ^ left) right)
    all;
  rule '=';
  Format.fprintf ppf "* Based on a 2,000 calorie daily diet.@]"

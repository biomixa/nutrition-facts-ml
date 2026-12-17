open Nutrition_facts

let failures = ref 0

let check label ok =
  if not ok then begin
    incr failures;
    Printf.printf "FAIL %s\n" label
  end

let shows n x expected =
  let got = to_string n (round n x) in
  check (Printf.sprintf "%s %g: %s <> %s" (name n) x got expected) (got = expected)

let dv n x expected =
  check (Printf.sprintf "%%DV %s %g" (name n) x) (percent n x = expected)

let () =
  shows Calories 4.9 "0"; shows Calories 47.5 "50"; shows Calories 52. "50";
  shows Calories 55. "60"; shows Calories 247. "250";
  shows Total_fat 0.49 "0g"; shows Total_fat 2.3 "2.5g"; shows Total_fat 5.4 "5g";
  shows Cholesterol 1.9 "0mg"; shows Cholesterol 3. "less than 5mg";
  shows Cholesterol 17.5 "20mg";
  shows Sodium 4. "0mg"; shows Sodium 137.5 "140mg"; shows Sodium 144. "140mg";
  shows Sodium 145. "150mg";
  shows Protein 0.6 "less than 1g"; shows Dietary_fiber 2.5 "3g";
  shows Vitamin_d 1.15 "1.2mcg"; shows Iron 0.04 "0mg"; shows Calcium 264. "260mg";
  dv Total_fat 8. (Some 10); dv Sodium 160. (Some 7); dv Calcium 260. (Some 20);
  dv Iron 8. (Some 45); dv Potassium 240. (Some 6); dv Total_sugars 12. None;
  check "range calories 50" (range Calories (Amount 50.) = Some (47.5, 55.));
  check "range fat 0" (range Total_fat (Amount 0.) = Some (0., 0.5));
  check "range fat 5" (range Total_fat (Amount 5.) = Some (4.75, 5.5));
  check "range protein <1" (range Protein (Less_than 1.) = Some (0.5, 1.));
  check "range impossible" (range Calories (Amount 7.) = None);
  check "range impossible sodium" (range Sodium (Amount 145.) = None);
  (* Every amount must sit inside the range of its own declaration. *)
  List.iter
    (fun n ->
      for i = 0 to 60_000 do
        let x = float_of_int i /. 80. in
        match range n (round n x) with
        | Some (lo, hi) when lo -. 1e-6 <= x && x < hi +. 1e-6 -> ()
        | _ -> check (Printf.sprintf "round trip %s %g" (name n) x) false
      done)
    all;
  List.iter
    (fun x ->
      check "invalid amount"
        (match round Protein x with
         | _ -> false
         | exception Invalid_argument _ -> true))
    [ -1.; nan; infinity ];
  let p =
    { servings = "about 8"; serving_size = "4 crackers (45g)";
      amounts =
        [ (Calories, 240.); (Total_fat, 16.3); (Saturated_fat, 2.1);
          (Sodium, 222.); (Total_carbohydrate, 18.2); (Dietary_fiber, 4.7);
          (Total_sugars, 0.6); (Added_sugars, 0.); (Protein, 7.9); (Iron, 2.1) ] }
  in
  let text = Format.asprintf "%a" pp p in
  print_endline text;
  check "panel width"
    (List.for_all (fun l -> String.length l <= 41) (String.split_on_char '\n' text));
  check "scale" (List.assoc Protein (scale 2. p).amounts = 15.8);
  if !failures > 0 then exit 1

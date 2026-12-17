# nutrition-facts

An OCaml library for the arithmetic behind a US Nutrition Facts label. It has no dependencies beyond the standard
library and works from OCaml 4.08.

```
opam install nutrition-facts
```

## Round an amount

The rules in [21 CFR 101.9(c)](https://www.ecfr.gov/current/title-21/section-101.9) differ by nutrient and by size.
Sodium moves in steps of 5 mg up to 140 mg and 10 mg after that, fat in steps of 0.5 g below 5 g, and small amounts of
protein or fiber are worded instead of numbered.

```ocaml
open Nutrition_facts

let () =
  print_endline (to_string Total_fat (round Total_fat 2.3));   (* 2.5g *)
  print_endline (to_string Protein (round Protein 0.6));       (* less than 1g *)
  assert (percent Calcium 260. = Some 20)
```

`percent` takes the unrounded amount. Vitamins and minerals use steps of 2%, 5% and 10%, everything else 1%.

## Read a label backwards

`range` answers the opposite question: which true amounts end up as this figure?

```ocaml
let () =
  assert (range Calories (Amount 50.) = Some (47.5, 55.));
  assert (range Total_fat (Amount 0.) = Some (0., 0.5));
  assert (range Calories (Amount 7.) = None)  (* no label can say this *)
```

This matters when you multiply label values. "0 g fat" in a 2 g scoop can still be almost 0.5 g, and ten scoops can be
almost 5 g. Our guide on
[how to read a supplement label](https://biomixa.com/blogs/news/reading-a-colostrum-label) covers the rest of the panel
for a one-ingredient powder.

## Print a panel

```ocaml
let () =
  Format.printf "%a@." pp
    { servings = "about 8";
      serving_size = "4 crackers (45g)";
      amounts = [ (Calories, 240.); (Total_fat, 16.3); (Sodium, 222.); (Protein, 7.9) ] }
```

```
Nutrition Facts
about 8 servings per container
Serving size            4 crackers (45g)
========================================
Calories                             240
----------------------------------------
                          % Daily Value*
Total Fat 16g                        21%
Sodium 220mg                         10%
Protein 8g
========================================
* Based on a 2,000 calorie daily diet.
```

Protein is printed without a percentage, because that figure has to be corrected for protein quality first.

## Limits

The library covers the figures for adults and children of 4 years and older. It does not cover infant foods, the list of
nutrients a product must declare, package sizes or claims. Check a real label with the regulation or a food lawyer.

MIT license. Maintained by BIOMIXA, Irvine, California.

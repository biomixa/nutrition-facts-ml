(lang dune 3.0)
(name nutrition-facts)
(version 1.0.0)
(generate_opam_files true)
(source (github biomixa/nutrition-facts-ml))
(license MIT)
(authors "BIOMIXA <biomixastore@gmail.com>")
(maintainers "BIOMIXA <biomixastore@gmail.com>")
(package
 (name nutrition-facts)
 (synopsis "Round nutrient amounts and render US Nutrition Facts panels")
 (description
  "Applies the rounding rules of 21 CFR 101.9 to calories, macronutrients, sodium, vitamins and minerals, computes % Daily Values, prints a plain-text Nutrition Facts panel, and works backwards: given a rounded label figure it returns the range of true amounts that could stand behind it. No dependencies beyond the standard library.")
 (tags ("nutrition" "food" "label" "rounding" "fda"))
 (depends
  (ocaml (>= 4.08))))

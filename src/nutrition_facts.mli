(** Rounding and layout rules of the US Nutrition Facts label.

    The rules follow 21 CFR 101.9(c) and the Daily Values for adults and
    children of 4 years and older in 101.9(c)(8)(iv) and (c)(9). The library
    does arithmetic only. It does not decide which nutrients a label has to
    list or whether a product may use a claim. *)

(** {1 Nutrients} *)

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

val all : nutrient list
(** Every nutrient, in label order. *)

val name : nutrient -> string
(** The name printed on the label, for example ["Total Fat"]. *)

val unit_ : nutrient -> string
(** ["g"], ["mg"], ["mcg"], or [""] for calories. *)

val daily_value : nutrient -> float option
(** Daily Value in the unit of {!unit_}. [None] for calories, trans fat and
    total sugars, which have none. *)

(** {1 Rounding amounts} *)

(** A declared amount. Some small amounts are worded, not numbered. *)
type declared =
  | Amount of float
  | Less_than of float  (** "less than 1g", "less than 5mg" *)

val round : nutrient -> float -> declared
(** [round n x] is the amount a label may declare when one serving holds [x].
    Halves round up.
    @raise Invalid_argument if [x] is negative, infinite or not a number. *)

val to_string : nutrient -> declared -> string
(** For example ["2.5g"], ["less than 5mg"], ["140"]. *)

(** {1 Percent Daily Value} *)

val percent : nutrient -> float -> int option
(** [percent n x] is the declared % Daily Value for an unrounded amount [x].
    Macronutrients round to the nearest 1%. Vitamins and minerals use steps of
    2% up to 10%, 5% up to 50% and 10% above that. [None] if the nutrient has no
    Daily Value.
    @raise Invalid_argument as {!round}. *)

(** {1 Reading a label backwards} *)

val range : nutrient -> declared -> (float * float) option
(** [range n d] is [Some (lo, hi)] when every amount [x] with
    [lo <= x && x < hi] is declared as [d], and [None] when [d] is not a figure
    the rules can produce, such as [Amount 7.] for calories. *)

(** {1 Panels} *)

type panel = {
  servings : string;  (** For example ["about 8"]. *)
  serving_size : string;  (** For example ["2/3 cup (55g)"]. *)
  amounts : (nutrient * float) list;
      (** Unrounded amounts in one serving, in any order. Nutrients that are
          not in the list are left out of the panel. *)
}

val scale : float -> panel -> panel
(** [scale k p] multiplies all amounts by [k]. The two text fields stay as they
    are. *)

val pp : Format.formatter -> panel -> unit
(** Prints a plain-text panel in label order. *)

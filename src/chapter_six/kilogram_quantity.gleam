/// Gleam has no F# units of measure. A distinct wrapper stands in for
/// `decimal<kg>`: a metre value cannot be passed here.
pub type Kilograms {
  Kilograms(amount: Float)
}

/// Between 0.05 and 100.00 kilograms. Opaque, so the range is checked once.
pub opaque type KilogramQuantity {
  KilogramQuantity(amount: Kilograms)
}

pub fn create(amount: Kilograms) -> Result(KilogramQuantity, String) {
  let Kilograms(kilos) = amount
  case kilos <. 0.05 {
    True -> Error("KilogramQuantity can not be less than 0.05")
    False ->
      case kilos >. 100.0 {
        True -> Error("KilogramQuantity can not be more than 100.00")
        False -> Ok(KilogramQuantity(amount))
      }
  }
}

pub fn value(quantity: KilogramQuantity) -> Kilograms {
  let KilogramQuantity(amount) = quantity
  amount
}

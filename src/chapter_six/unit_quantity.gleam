/// Bounded integer quantity. The constructor is opaque, which is Gleam's
/// equivalent of F#'s `private` union case: other modules cannot build a
/// `UnitQuantity` except through `create`.
pub opaque type UnitQuantity {
  UnitQuantity(qty: Int)
}

/// int -> Result<UnitQuantity, string>
pub fn create(qty: Int) -> Result(UnitQuantity, String) {
  case qty < 1 {
    True -> Error("UnitQuantity can not be negative")
    False ->
      case qty > 1000 {
        True -> Error("UnitQuantity can not be more than 1000")
        False -> Ok(UnitQuantity(qty))
      }
  }
}

/// Return the wrapped value.
pub fn value(quantity: UnitQuantity) -> Int {
  let UnitQuantity(qty) = quantity
  qty
}

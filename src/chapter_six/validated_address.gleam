import gleam/option.{type Option, None, Some}

pub type UnvalidatedAddress {
  UnvalidatedAddress(value: String)
}

pub opaque type ValidatedAddress {
  ValidatedAddress(value: String)
}

/// Book: `UnvalidatedAddress -> ValidatedAddress option`
pub type AddressValidationService =
  fn(UnvalidatedAddress) -> Option(ValidatedAddress)

pub fn address_validation_service() -> AddressValidationService {
  validate_address
}

pub fn validate_address(
  address: UnvalidatedAddress,
) -> Option(ValidatedAddress) {
  let UnvalidatedAddress(value) = address
  case value == "" {
    True -> None
    False -> Some(ValidatedAddress(value))
  }
}

pub fn address_value(address: ValidatedAddress) -> String {
  let ValidatedAddress(value) = address
  value
}

pub type UnvalidatedOrder {
  UnvalidatedOrder(shipping_address: UnvalidatedAddress)
}

pub type ValidatedOrder {
  ValidatedOrder(shipping_address: ValidatedAddress)
}

pub fn validate_shipping_address(
  order: UnvalidatedOrder,
) -> Result(ValidatedOrder, Nil) {
  let UnvalidatedOrder(shipping_address) = order
  case validate_address(shipping_address) {
    Some(shipping_address) -> Ok(ValidatedOrder(shipping_address))
    None -> Error(Nil)
  }
}

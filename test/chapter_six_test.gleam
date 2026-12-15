import chapter_six/kilogram_quantity
import chapter_six/money_transfer
import chapter_six/non_empty_list
import chapter_six/order
import chapter_six/unit_quantity
import chapter_six/validated_address
import chapter_six/verified_email
import chapter_six/widget_code
import gleam/option.{None, Some}
import gleeunit/should

// === The Integrity of Simple Values ===

pub fn unit_quantity_accepts_the_inclusive_bounds_test() {
  let assert Ok(lower) = unit_quantity.create(1)
  let assert Ok(upper) = unit_quantity.create(1000)
  unit_quantity.value(lower) |> should.equal(1)
  unit_quantity.value(upper) |> should.equal(1000)
}

pub fn unit_quantity_rejects_values_outside_the_range_test() {
  // The book uses one message for every qty < 1, including zero.
  unit_quantity.create(0)
  |> should.equal(Error("UnitQuantity can not be negative"))
  unit_quantity.create(-1)
  |> should.equal(Error("UnitQuantity can not be negative"))
  unit_quantity.create(1001)
  |> should.equal(Error("UnitQuantity can not be more than 1000"))
}

// Constructing `UnitQuantity(1)` from this module is a compile error:
// the type is opaque. The F# snippet `let unitQty = UnitQuantity 1`
// fails for the same reason.

pub fn widget_code_requires_w_and_four_digits_test() {
  let assert Ok(code) = widget_code.create("W1234")
  widget_code.value(code) |> should.equal("W1234")

  widget_code.create("W123")
  |> should.equal(Error("WidgetCode must start with W and 4 digits"))
  widget_code.create("W12345")
  |> should.equal(Error("WidgetCode must start with W and 4 digits"))
  widget_code.create("X1234")
  |> should.equal(Error("WidgetCode must start with W and 4 digits"))
  widget_code.create("W12A4")
  |> should.equal(Error("WidgetCode must start with W and 4 digits"))
}

// === Units of Measure ===
//
// Gleam has no units of measure. `Kilograms` and `Meters` are distinct
// types, so the compiler rejects `five_kilos == five_meters` and a list
// that contains both. `KilogramQuantity` then adds the numeric range.

pub type Meters {
  Meters(amount: Float)
}

pub fn kilogram_quantity_accepts_weights_in_range_test() {
  let assert Ok(lower) =
    kilogram_quantity.create(kilogram_quantity.Kilograms(0.05))
  let assert Ok(upper) =
    kilogram_quantity.create(kilogram_quantity.Kilograms(100.0))
  kilogram_quantity.value(lower)
  |> should.equal(kilogram_quantity.Kilograms(0.05))
  kilogram_quantity.value(upper)
  |> should.equal(kilogram_quantity.Kilograms(100.0))
}

pub fn kilogram_quantity_rejects_weights_out_of_range_test() {
  kilogram_quantity.create(kilogram_quantity.Kilograms(0.04))
  |> should.equal(Error("KilogramQuantity can not be less than 0.05"))
  kilogram_quantity.create(kilogram_quantity.Kilograms(100.01))
  |> should.equal(Error("KilogramQuantity can not be more than 100.00"))
}

pub fn metres_are_a_different_type_from_kilograms_test() {
  let five_kilos = kilogram_quantity.Kilograms(5.0)
  let five_meters = Meters(5.0)
  // five_kilos == five_meters
  // list of Kilograms cannot contain five_meters
  let _ = #(five_kilos, five_meters)
  five_kilos |> should.equal(kilogram_quantity.Kilograms(5.0))
}

// === Enforcing Invariants with the Type System ===

pub type PlaceholderOrderLine {
  PlaceholderOrderLine
}

pub type OrderWithLines {
  OrderWithLines(order_lines: non_empty_list.NonEmptyList(PlaceholderOrderLine))
}

pub fn non_empty_list_always_keeps_one_element_test() {
  let items =
    non_empty_list.singleton(1)
    |> non_empty_list.add(2)
    |> non_empty_list.add(3)
  items |> non_empty_list.to_list |> should.equal([1, 2, 3])

  let assert Ok(without_two) = non_empty_list.remove(items, 2)
  without_two |> non_empty_list.to_list |> should.equal([1, 3])

  let only = non_empty_list.singleton(1)
  non_empty_list.remove(only, 1) |> should.equal(Error(Nil))

  let _order =
    OrderWithLines(order_lines: non_empty_list.singleton(PlaceholderOrderLine))
}

// === Capturing Business Rules in the Type System ===

pub type CustomerEmailFlag {
  CustomerEmailFlag(email_address: String, is_verified: Bool)
}

pub fn verified_email_is_a_different_type_test() {
  let flag = CustomerEmailFlag("ada@example.com", False)
  flag.is_verified |> should.equal(False)

  let unverified = verified_email.EmailAddress("ada@example.com")
  let customer = verified_email.Unverified(unverified)
  customer
  |> should.equal(
    verified_email.Unverified(verified_email.EmailAddress("ada@example.com")),
  )

  let verified = verified_email.mark_verified(unverified)
  verified_email.address(verified) |> should.equal("ada@example.com")
  verified_email.password_reset_workflow()(verified)
  // send_password_reset_email(unverified) does not type-check:
  // the function requires VerifiedEmailAddress.
}

pub type Name {
  Name(value: String)
}

pub type EmailContactInfo {
  EmailContactInfo(value: String)
}

pub type PostalContactInfo {
  PostalContactInfo(value: String)
}

pub type ContactRequiringBoth {
  ContactRequiringBoth(
    name: Name,
    email: EmailContactInfo,
    address: PostalContactInfo,
  )
}

pub type ContactWithOptionalFields {
  ContactWithOptionalFields(
    name: Name,
    email: option.Option(EmailContactInfo),
    address: option.Option(PostalContactInfo),
  )
}

pub type BothContactMethods {
  BothContactMethods(email: EmailContactInfo, address: PostalContactInfo)
}

pub type ContactInfo {
  EmailOnly(EmailContactInfo)
  AddrOnly(PostalContactInfo)
  EmailAndAddr(BothContactMethods)
}

pub type Contact {
  Contact(name: Name, contact_info: ContactInfo)
}

pub fn contact_info_has_exactly_three_cases_test() {
  let email = EmailContactInfo("ada@example.com")
  let address = PostalContactInfo("1 Road")
  let name = Name("Ada")

  Contact(name, EmailOnly(email)).contact_info
  |> should.equal(EmailOnly(email))
  Contact(name, AddrOnly(address)).contact_info
  |> should.equal(AddrOnly(address))
  Contact(name, EmailAndAddr(BothContactMethods(email, address))).contact_info
  |> should.equal(EmailAndAddr(BothContactMethods(email, address)))

  ContactRequiringBoth(name, email, address).name |> should.equal(name)
  ContactWithOptionalFields(name, Some(email), None).name |> should.equal(name)
}

pub fn validated_order_carries_a_validated_address_test() {
  let order =
    validated_address.UnvalidatedOrder(validated_address.UnvalidatedAddress(
      "1 Road",
    ))
  let assert Ok(validated) = validated_address.validate_shipping_address(order)
  validated.shipping_address
  |> validated_address.address_value
  |> should.equal("1 Road")
}

pub fn empty_address_fails_validation_test() {
  let service = validated_address.address_validation_service()
  service(validated_address.UnvalidatedAddress("")) |> should.equal(None)
}

// === Consistency Within a Single Aggregate ===

pub fn changing_a_line_recomputes_the_amount_to_bill_test() {
  let original =
    order.Order(
      order_lines: [
        order.OrderLine(order.OrderLineId(1), 10),
        order.OrderLine(order.OrderLineId(2), 5),
      ],
      amount_to_bill: 999,
    )
  let assert Ok(updated) =
    order.change_order_line_price(original, order.OrderLineId(2), 8)
  updated.amount_to_bill |> should.equal(18)
  updated.order_lines
  |> should.equal([
    order.OrderLine(order.OrderLineId(1), 10),
    order.OrderLine(order.OrderLineId(2), 8),
  ])
}

pub fn changing_a_missing_line_is_an_error_test() {
  let original =
    order.Order(
      order_lines: [order.OrderLine(order.OrderLineId(1), 10)],
      amount_to_bill: 10,
    )
  order.change_order_line_price(original, order.OrderLineId(9), 4)
  |> should.equal(Error(Nil))
}

// === Consistency Between Aggregates in the Same Context ===

pub fn money_transfer_is_its_own_aggregate_test() {
  let transfer =
    money_transfer.MoneyTransfer(
      id: money_transfer.MoneyTransferId(1),
      to_account: money_transfer.AccountId(10),
      from_account: money_transfer.AccountId(20),
      amount: money_transfer.Money(50),
    )
  transfer.amount |> should.equal(money_transfer.Money(50))
}

pub fn non_negative_money_rejects_a_negative_balance_test() {
  let assert Ok(zero) = money_transfer.non_negative_money(0)
  money_transfer.money_value(zero) |> should.equal(0)
  money_transfer.non_negative_money(-1)
  |> should.equal(Error("NonNegativeMoney can not be negative"))
}

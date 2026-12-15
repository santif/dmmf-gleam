pub type MoneyTransferId {
  MoneyTransferId(id: Int)
}

pub type AccountId {
  AccountId(id: Int)
}

pub type Money {
  Money(amount: Int)
}

pub type MoneyTransfer {
  MoneyTransfer(
    id: MoneyTransferId,
    to_account: AccountId,
    from_account: AccountId,
    amount: Money,
  )
}

/// Shared constraint from the end of the chapter: a balance that must not
/// go below zero. Opaque so every aggregate uses the same constructor.
pub opaque type NonNegativeMoney {
  NonNegativeMoney(amount: Int)
}

pub fn non_negative_money(amount: Int) -> Result(NonNegativeMoney, String) {
  case amount < 0 {
    True -> Error("NonNegativeMoney can not be negative")
    False -> Ok(NonNegativeMoney(amount))
  }
}

pub fn money_value(amount: NonNegativeMoney) -> Int {
  let NonNegativeMoney(amount) = amount
  amount
}

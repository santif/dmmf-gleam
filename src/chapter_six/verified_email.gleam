pub type EmailAddress {
  EmailAddress(value: String)
}

/// Only this module can build a verified address. Callers start from
/// `EmailAddress` and have to go through `mark_verified`.
pub opaque type VerifiedEmailAddress {
  VerifiedEmailAddress(value: String)
}

pub type CustomerEmail {
  Unverified(EmailAddress)
  Verified(VerifiedEmailAddress)
}

pub fn mark_verified(email: EmailAddress) -> VerifiedEmailAddress {
  let EmailAddress(value) = email
  VerifiedEmailAddress(value)
}

pub fn address(email: VerifiedEmailAddress) -> String {
  let VerifiedEmailAddress(value) = email
  value
}

/// Book: `VerifiedEmailAddress -> ...`
pub type SendPasswordResetEmail =
  fn(VerifiedEmailAddress) -> Nil

pub fn send_password_reset_email(email: VerifiedEmailAddress) -> Nil {
  let VerifiedEmailAddress(_) = email
  Nil
}

pub fn password_reset_workflow() -> SendPasswordResetEmail {
  send_password_reset_email
}

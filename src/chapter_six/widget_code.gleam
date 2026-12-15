import gleam/list
import gleam/string

/// Product code that must start with "W" and then four digits.
/// Opaque so callers go through `create`.
pub opaque type WidgetCode {
  WidgetCode(code: String)
}

pub fn create(code: String) -> Result(WidgetCode, String) {
  case code {
    "W" <> digits ->
      case string_is_four_digits(digits) {
        True -> Ok(WidgetCode(code))
        False -> Error("WidgetCode must start with W and 4 digits")
      }
    _ -> Error("WidgetCode must start with W and 4 digits")
  }
}

pub fn value(code: WidgetCode) -> String {
  let WidgetCode(code) = code
  code
}

fn string_is_four_digits(digits: String) -> Bool {
  case string.length(digits) == 4 {
    False -> False
    True -> {
      string.to_graphemes(digits)
      |> list.all(is_digit)
    }
  }
}

fn is_digit(character: String) -> Bool {
  case character {
    "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" -> True
    _ -> False
  }
}

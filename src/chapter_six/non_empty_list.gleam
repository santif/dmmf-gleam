import gleam/list

/// A list that always has a first element. Emptiness is not representable.
pub type NonEmptyList(item) {
  NonEmptyList(first: item, rest: List(item))
}

pub fn singleton(first: item) -> NonEmptyList(item) {
  NonEmptyList(first, [])
}

pub fn add(items: NonEmptyList(item), item: item) -> NonEmptyList(item) {
  let NonEmptyList(first, rest) = items
  NonEmptyList(first, list.append(rest, [item]))
}

/// Drop the first matching element. Removing the only element fails,
/// because the result would be empty.
pub fn remove(
  items: NonEmptyList(item),
  target: item,
) -> Result(NonEmptyList(item), Nil) {
  let NonEmptyList(first, rest) = items
  case first == target {
    True -> from_list(rest)
    False -> Ok(NonEmptyList(first, remove_first(rest, target)))
  }
}

pub fn to_list(items: NonEmptyList(item)) -> List(item) {
  let NonEmptyList(first, rest) = items
  [first, ..rest]
}

fn from_list(items: List(item)) -> Result(NonEmptyList(item), Nil) {
  case items {
    [] -> Error(Nil)
    [first, ..rest] -> Ok(NonEmptyList(first, rest))
  }
}

fn remove_first(items: List(item), target: item) -> List(item) {
  case items {
    [] -> []
    [first, ..rest] ->
      case first == target {
        True -> rest
        False -> [first, ..remove_first(rest, target)]
      }
  }
}

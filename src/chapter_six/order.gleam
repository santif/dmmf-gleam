import gleam/list
import gleam/result

pub type OrderLineId {
  OrderLineId(id: Int)
}

pub type OrderLine {
  OrderLine(id: OrderLineId, price: Int)
}

pub type Order {
  Order(order_lines: List(OrderLine), amount_to_bill: Int)
}

/// Replace one line's price and recompute the total from the lines.
/// The book's `findOrderLine` throws when the id is missing. This returns
/// `Error(Nil)` instead, so the function is total.
pub fn change_order_line_price(
  order: Order,
  order_line_id: OrderLineId,
  new_price: Int,
) -> Result(Order, Nil) {
  use _line <- result.try(find_order_line(order.order_lines, order_line_id))
  let new_order_line = OrderLine(id: order_line_id, price: new_price)
  let new_order_lines =
    replace_order_line(order.order_lines, order_line_id, new_order_line)
  let new_amount_to_bill =
    list.fold(new_order_lines, 0, fn(total, line) { total + line.price })
  Ok(Order(order_lines: new_order_lines, amount_to_bill: new_amount_to_bill))
}

fn find_order_line(
  lines: List(OrderLine),
  order_line_id: OrderLineId,
) -> Result(OrderLine, Nil) {
  list.find(lines, fn(line) { line.id == order_line_id })
}

fn replace_order_line(
  lines: List(OrderLine),
  order_line_id: OrderLineId,
  new_order_line: OrderLine,
) -> List(OrderLine) {
  list.map(lines, fn(line) {
    case line.id == order_line_id {
      True -> new_order_line
      False -> line
    }
  })
}

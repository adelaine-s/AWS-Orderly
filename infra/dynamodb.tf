//expected input: {name, price, stock, category}
resource "aws_dynamodb_table" "products" {
  name         = "products"
  hash_key     = "product_id"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "product_id"
    type = "S"
  }
}

//expected input: {name, email, city}
resource "aws_dynamodb_table" "customers" {
  name         = "customers"
  hash_key     = "customer_id"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "customer_id"
    type = "S"
  }
}

//expected input: {customer_id, items: [{product_id, quantity}], total_amount, status}
resource "aws_dynamodb_table" "orders" {
  name         = "orders"
  hash_key     = "order_id"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "order_id"
    type = "S"
  }
}

//core lambda
resource "aws_lambda_function" "core_lambda_container" {
  function_name = "${var.prefix}-core-lambda"
  role          = aws_iam_role.core_lambda.arn
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.img_repo.repository_url}:core-${var.image_tag}"

  image_config {
    command = ["app.lambda_handler"]
  }

  environment {
    variables = {
      FLOCI_ENDPOINT  = var.aws_endpoint
      REGION          = var.region
      ORDER_QUEUE_URL = aws_sqs_queue.order_queue.url
      PRODUCTS_TABLE  = aws_dynamodb_table.products.name
      CUSTOMERS_TABLE = aws_dynamodb_table.customers.name
      ORDERS_TABLE    = aws_dynamodb_table.orders.name
    }
  }

  memory_size   = 512
  timeout       = 30
  architectures = ["arm64"]
}

//order-processor lambda
resource "aws_lambda_function" "order_processor_lambda_container" {
  function_name = "${var.prefix}-order-processor-lambda"
  role          = aws_iam_role.order_processor.arn
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.img_repo.repository_url}:order-processor-${var.image_tag}"

  image_config {
    command = ["app.lambda_handler"]
  }

  environment {
    variables = {
      FLOCI_ENDPOINT = var.aws_endpoint
      REGION         = var.region
      SNS_TOPIC_ARN  = aws_sns_topic.new_order.arn
      ORDERS_TABLE   = aws_dynamodb_table.orders.name
    }
  }

  memory_size   = 512
  timeout       = 30
  architectures = ["arm64"]
}

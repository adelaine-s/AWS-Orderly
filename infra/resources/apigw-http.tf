resource "aws_apigatewayv2_api" "http-api" {
  name          = "${var.prefix}-api-gw-http"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST", "OPTIONS"]
    allow_headers = ["Authorization", "Content-Type", "X-User-Id"]
  }
}

resource "aws_apigatewayv2_integration" "api-gw-integration" {
  api_id                 = aws_apigatewayv2_api.http-api.id
  integration_type       = "AWS_PROXY"
  integration_method     = "POST"
  integration_uri        = aws_lambda_function.core_lambda_container.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "list_products" {
  api_id    = aws_apigatewayv2_api.http-api.id
  route_key = "GET /products"
  target    = "integrations/${aws_apigatewayv2_integration.api-gw-integration.id}"
}

resource "aws_apigatewayv2_route" "get_product" {
  api_id    = aws_apigatewayv2_api.http-api.id
  route_key = "GET /products/{id}"
  target    = "integrations/${aws_apigatewayv2_integration.api-gw-integration.id}"
}

resource "aws_apigatewayv2_route" "create_product" {
  api_id    = aws_apigatewayv2_api.http-api.id
  route_key = "POST /products"
  target    = "integrations/${aws_apigatewayv2_integration.api-gw-integration.id}"
}

resource "aws_apigatewayv2_route" "create_customer" {
  api_id    = aws_apigatewayv2_api.http-api.id
  route_key = "POST /customers"
  target    = "integrations/${aws_apigatewayv2_integration.api-gw-integration.id}"
}

resource "aws_apigatewayv2_route" "get_customer" {
  api_id    = aws_apigatewayv2_api.http-api.id
  route_key = "GET /customers/{id}"
  target    = "integrations/${aws_apigatewayv2_integration.api-gw-integration.id}"
}

resource "aws_apigatewayv2_route" "create_order" {
  api_id    = aws_apigatewayv2_api.http-api.id
  route_key = "POST /orders"
  target    = "integrations/${aws_apigatewayv2_integration.api-gw-integration.id}"
}

resource "aws_apigatewayv2_route" "get_orders" {
  api_id    = aws_apigatewayv2_api.http-api.id
  route_key = "GET /orders/{id}"
  target    = "integrations/${aws_apigatewayv2_integration.api-gw-integration.id}"
}

resource "aws_apigatewayv2_stage" "dev" {
  api_id      = aws_apigatewayv2_api.http-api.id
  name        = "dev"
  auto_deploy = true
}

resource "aws_lambda_permission" "apigw_invoke_core" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.core_lambda_container.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http-api.execution_arn}/*/*"
}


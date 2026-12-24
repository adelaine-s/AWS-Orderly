output "apigateway_url" {
  value = "${aws_apigatewayv2_api.http-api.api_endpoint}/${aws_apigatewayv2_stage.dev.name}"
}

output "api_id" {
  value = aws_apigatewayv2_api.http-api.id
}

output "ecr_repository_url" {
  value = aws_ecr_repository.img_repo.repository_url
}

output "website_url" {
  value = "http://${aws_s3_bucket_website_configuration.website.website_endpoint}"
}

output "order_queue_url" {
  value = aws_sqs_queue.order_queue.url
}

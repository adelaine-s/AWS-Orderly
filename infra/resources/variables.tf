variable "prefix" {
  description = "Prefix added to every resource name"
  type        = string
}

variable "region" {
  description = "AWS region to deploy into"
  type        = string
}

variable "image_tag" {
  description = "Tag of the lambda images in ECR"
  type        = string
}

variable "aws_endpoint" {
  description = "Floci URL for dev. Empty string = real AWS"
  type        = string
}

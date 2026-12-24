variable "prefix" {
  description = "Prefix added to every resource name"
  type        = string
}

variable "region" {
  type = string
}

variable "image_tag" {
  description = "Tag of the lambda images in ECR"
  type        = string
  default     = "bootstrap"
}

variable "aws_endpoint" {
  description = "Floci URL for dev. Empty string = real AWS"
  type        = string
  default     = "http://floci:4566"
}

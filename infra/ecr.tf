resource "aws_ecr_repository" "img_repo" {
  name                 = "${var.prefix}-img-repo"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}

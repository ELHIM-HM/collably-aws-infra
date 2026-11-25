resource "aws_ecr_repository" "ecr_repository" {
  name                 = "collably/api"
  image_tag_mutability = "IMMUTABLE"

  # infra teardown will delete stored images.
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

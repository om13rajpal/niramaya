# Files live in Supabase Storage (S3 compatible, see the S3_* parameters), so there is no bucket here.
resource "aws_ecr_repository" "app" {
  for_each             = toset(["niramaya-api", "niramaya-web", "niramaya-admin", "niramaya-bot"])
  name                 = each.key
  image_tag_mutability = "MUTABLE"
  force_delete         = true
}

resource "aws_ecr_lifecycle_policy" "app" {
  for_each   = aws_ecr_repository.app
  repository = each.value.name
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep the last 2 images"
      selection    = { tagStatus = "any", countType = "imageCountMoreThan", countNumber = 2 }
      action       = { type = "expire" }
    }]
  })
}

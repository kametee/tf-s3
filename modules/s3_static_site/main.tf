resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = true
}

resource "aws_s3_object" "site_files" {
  for_each = fileset(var.site_dir, "**")

  bucket = aws_s3_bucket.this.id
  key    = each.value
  source = "${var.site_dir}/${each.value}"

  etag = filemd5("${var.site_dir}/${each.value}")

  content_type = lookup({
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
  }, element(split(".", each.value), length(split(".", each.value)) - 1), "application/octet-stream")
}

resource "aws_s3_bucket_policy" "public_read" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = ["s3:GetObject"]
        Resource  = ["${aws_s3_bucket.this.arn}/*"]
      }
    ]
  })
}
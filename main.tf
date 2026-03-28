locals {
  files = fileset("${path.module}/site", "**")
}

resource "aws_s3_bucket" "test" {
  bucket = var.bucket_name
}

resource "aws_s3_object" "files" {
  for_each = { for f in local.files : f => f }

  bucket = aws_s3_bucket.test.bucket
  key    = each.value
  source = "${path.module}/site/${each.value}"

  etag = filemd5("${path.module}/site/${each.value}")

  content_type = lookup({
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
  }, element(split(".", each.value), length(split(".", each.value)) - 1), "application/octet-stream")
}
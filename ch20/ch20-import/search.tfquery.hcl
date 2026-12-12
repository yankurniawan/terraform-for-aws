# Lists the log groups in the region. Run with: terraform query
list "aws_cloudwatch_log_group" "all" {
  provider = aws
  limit    = 200
}

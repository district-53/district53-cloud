data "archive_file" "scheduler_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda_function.py"
  output_path = "${path.module}/lambda_function.zip"
}

resource "aws_iam_role" "scheduler_role" {
  name = "${var.name_prefix}-ec2-auto-stop-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "scheduler_policy" {
  name = "${var.name_prefix}-ec2-auto-stop-policy"
  role = aws_iam_role.scheduler_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:StopInstances"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_lambda_function" "ec2_stopper" {
  filename         = data.archive_file.scheduler_zip.output_path
  function_name    = "${var.name_prefix}-ec2-auto-stop"
  role             = aws_iam_role.scheduler_role.arn
  handler          = "lambda_function.handler"
  runtime          = "python3.12"
  source_code_hash = data.archive_file.scheduler_zip.output_base64sha256
  timeout          = 30

  environment {
    variables = {
      TAG_KEY     = var.schedule_tag_key
      TAG_VALUE   = var.schedule_tag_value
      NAME_PREFIX = var.filter_by_name_prefix ? var.name_prefix : ""
    }
  }
}

resource "aws_cloudwatch_event_rule" "stop_ec2" {
  name                = "${var.name_prefix}-ec2-evening-stop"
  description         = "Stops EC2 instances on schedule"
  schedule_expression = var.stop_cron
  state               = var.enable_auto_stop ? "ENABLED" : "DISABLED"
}

resource "aws_cloudwatch_event_target" "stop_ec2_target" {
  rule = aws_cloudwatch_event_rule.stop_ec2.name
  arn  = aws_lambda_function.ec2_stopper.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.ec2_stopper.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.stop_ec2.arn
}
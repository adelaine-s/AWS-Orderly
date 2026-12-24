resource "aws_sns_topic" "new_order" {
  name            = "${var.prefix}-order-notifications"
  delivery_policy = <<EOF
{
  "http": {
    "defaultHealthyRetryPolicy": {
      "minDelayTarget": 20,
      "maxDelayTarget": 20,
      "numRetries": 3,
      "numMaxDelayRetries": 0,
      "numNoDelayRetries": 0,
      "numMinDelayRetries": 0,
      "backoffFunction": "linear"
    },
    "disableSubscriptionOverrides": false,
    "defaultThrottlePolicy": {
      "maxReceivesPerSecond": 1
    }
  }
}
EOF
}

resource "aws_sqs_queue" "notification" {
  name = "${var.prefix}-order-notification-queue"
}

resource "aws_sqs_queue" "analytics" {
  name = "${var.prefix}-order-analytics-queue"
}

resource "aws_sns_topic_subscription" "notification" {
  topic_arn = aws_sns_topic.new_order.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.notification.arn
}

resource "aws_sns_topic_subscription" "analytics" {
  topic_arn = aws_sns_topic.new_order.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.analytics.arn
}

#grants sns topic permission to send messages to queues
resource "aws_sqs_queue_policy" "notification" {
  queue_url = aws_sqs_queue.notification.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "sns.amazonaws.com"
      }
      Action   = "sqs:SendMessage"
      Resource = aws_sqs_queue.notification.arn

      Condition = {
        ArnEquals = {
          "aws:SourceArn" = aws_sns_topic.new_order.arn
        }
      }
    }]
  })
}

resource "aws_sqs_queue_policy" "analytics" {
  queue_url = aws_sqs_queue.analytics.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "sns.amazonaws.com"
      }
      Action   = "sqs:SendMessage"
      Resource = aws_sqs_queue.analytics.arn

      Condition = {
        ArnEquals = {
          "aws:SourceArn" = aws_sns_topic.new_order.arn
        }
      }
    }]
  })
}
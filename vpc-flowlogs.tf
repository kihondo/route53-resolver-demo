#############################################################
# VPC Flow Logs
#############################################################

# IAM role for VPC Flow Logs to Allows VPC Flow Logs service to write to CloudWatch
resource "aws_iam_role" "flow_log_role" {
  name = "${var.frontend_prefix}-flow-log-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "${var.frontend_prefix}-flow-log-role"
    environment = "${var.frontend_environment}"
  }
}

# IAM policy for VPC Flow Logs - Permissions to create and write to CloudWatch log groups/streams
resource "aws_iam_role_policy" "flow_log_policy" {
  name = "${var.frontend_prefix}-flow-log-policy"
  role = aws_iam_role.flow_log_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# CloudWatch Log Group for VPC Flow Logs
resource "aws_cloudwatch_log_group" "vpc_flow_log_group" {
  name              = "/aws/vpc/flowlogs/${var.frontend_prefix}"
  retention_in_days = 7

  tags = {
    Name        = "${var.frontend_prefix}-vpc-flow-logs"
    environment = "${var.frontend_environment}"
  }
}

# VPC Flow Logs for the entire VPC to Captures all traffic in the entire VPC
resource "aws_flow_log" "vpc_flow_log" {
  iam_role_arn    = aws_iam_role.flow_log_role.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_log_group.arn
  traffic_type    = "ALL"
  vpc_id          = aws_vpc.frontend_vpc.id

  tags = {
    Name        = "${var.frontend_prefix}-vpc-flow-log"
    environment = "${var.frontend_environment}"
  }
}

# Flow Logs for Public Subnet01 to capture Specific logs for bastion host traffic
resource "aws_flow_log" "public_subnet01_flow_log" {
  iam_role_arn    = aws_iam_role.flow_log_role.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_log_group.arn
  traffic_type    = "ALL"
  subnet_id       = aws_subnet.frontend_public_subnet01.id

  tags = {
    Name        = "${var.frontend_prefix}-public-subnet01-flow-log"
    environment = "${var.frontend_environment}"
  }
}

# Flow Logs for Public Subnet02 to capture Specific logs for bastion host traffic
resource "aws_flow_log" "public_subnet02_flow_log" {
  iam_role_arn    = aws_iam_role.flow_log_role.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_log_group.arn
  traffic_type    = "ALL"
  subnet_id       = aws_subnet.frontend_public_subnet02.id

  tags = {
    Name        = "${var.frontend_prefix}-public-subnet02-flow-log"
    environment = "${var.frontend_environment}"
  }
}

# Flow Logs for Private Subnet01 to capture Specific logs for internal server traffic
resource "aws_flow_log" "private_subnet01_flow_log" {
  iam_role_arn    = aws_iam_role.flow_log_role.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_log_group.arn
  traffic_type    = "ALL"
  subnet_id       = aws_subnet.frontend_private_subnet01.id

  tags = {
    Name        = "${var.frontend_prefix}-private-subnet01-flow-log"
    environment = "${var.frontend_environment}"
  }
}

# Flow Logs for Private Subnet02 to capture Specific logs for internal server traffic
resource "aws_flow_log" "private_subnet02_flow_log" {
  iam_role_arn    = aws_iam_role.flow_log_role.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_log_group.arn
  traffic_type    = "ALL"
  subnet_id       = aws_subnet.frontend_private_subnet02.id

  tags = {
    Name        = "${var.frontend_prefix}-private-subnet02-flow-log"
    environment = "${var.frontend_environment}"
  }
}

# VPC Flow Logs for Private Instance01 (Network Interface Level) - More Granular logs for specific instance
# Instance-level logs show only:
# - SSH connections TO this specific instance
# - Web service traffic FROM this specific instance  
# - Package downloads BY this specific instance
resource "aws_flow_log" "private_instance01_flow_log" {
  iam_role_arn    = aws_iam_role.flow_log_role.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_log_group.arn
  traffic_type    = "ALL"
  eni_id          = aws_instance.frontend_private_instance01.primary_network_interface_id

  tags = {
    Name        = "${var.frontend_prefix}-private-instance01-flow-log"
    environment = "${var.frontend_environment}"
  }
}
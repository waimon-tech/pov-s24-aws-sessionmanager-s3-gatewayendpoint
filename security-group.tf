
#############################################################
# CUSTOMER SECURITY GROUP
#############################################################

resource "aws_security_group" "customer_sg" {
  name        = "${var.frontend_prefix}-customer-sg"
  description = "Customer service security group"
  vpc_id      = aws_vpc.frontend_vpc.id

  tags = {
    Name = "${var.frontend_prefix}-customer-sg"
  }
}


#############################################################
# ACCOUNT SECURITY GROUP
#############################################################

resource "aws_security_group" "account_sg" {
  name        = "${var.frontend_prefix}-account-sg"
  description = "Account service security group"
  vpc_id      = aws_vpc.frontend_vpc.id

  tags = {
    Name = "${var.frontend_prefix}-account-sg"
  }
}


#############################################################
# STATEMENT SECURITY GROUP
#############################################################

resource "aws_security_group" "statement_sg" {
  name        = "${var.frontend_prefix}-statement-sg"
  description = "Statement service security group"
  vpc_id      = aws_vpc.frontend_vpc.id

  tags = {
    Name = "${var.frontend_prefix}-statement-sg"
  }
}


#############################################################
# CUSTOMER -> ACCOUNT : PORT 9002
#############################################################
resource "aws_vpc_security_group_egress_rule" "customer_to_account" {
  security_group_id            = aws_security_group.customer_sg.id
  referenced_security_group_id = aws_security_group.account_sg.id

  ip_protocol = "tcp"
  from_port   = 9002
  to_port     = 9002
}


resource "aws_vpc_security_group_ingress_rule" "account_from_customer" {
  security_group_id            = aws_security_group.account_sg.id
  referenced_security_group_id = aws_security_group.customer_sg.id

  ip_protocol = "tcp"
  from_port   = 9002
  to_port     = 9002
}

#############################################################
# ACCOUNT -> STATEMENT : PORT 9003
#############################################################
resource "aws_vpc_security_group_egress_rule" "account_to_statement" {
  security_group_id            = aws_security_group.account_sg.id
  referenced_security_group_id = aws_security_group.statement_sg.id

  ip_protocol = "tcp"
  from_port   = 9003
  to_port     = 9003
}


resource "aws_vpc_security_group_ingress_rule" "statement_from_account" {
  security_group_id            = aws_security_group.statement_sg.id
  referenced_security_group_id = aws_security_group.account_sg.id

  ip_protocol = "tcp"
  from_port   = 9003
  to_port     = 9003
}
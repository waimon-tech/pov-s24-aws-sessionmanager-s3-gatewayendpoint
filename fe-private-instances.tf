
#############################################################
# FRONTEND PRIVATE INSTANCE 01 - CUSTOMER
# Packer Ubuntu AMI - SSM Agent removed
# Customer Service : Port 9001
# Upstream         : Account EC2 Port 9002
#############################################################

data "aws_ami" "fe_private_instance1_ami" {
  owners = ["272694330656"]

  filter {
    name   = "image-id"
    values = ["ami-0828857cf7fc8da7d"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}


resource "aws_instance" "frontend_private_instance01" {

  ami           = data.aws_ami.fe_private_instance1_ami.id
  instance_type = var.fe_instance_type
  subnet_id     = aws_subnet.frontend_private_subnet01.id

  iam_instance_profile = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids = [
    aws_security_group.customer_sg.id,
    aws_security_group.session_manager_sg.id
  ]

  user_data_replace_on_change = true

  user_data = <<-EOF
#!/bin/bash
set -euxo pipefail

exec > /var/log/user-data.log 2>&1

#############################################################
# 1. INSTALL SSM AGENT FROM S3
#############################################################

echo "Installing SSM Agent..."

wget -O /tmp/amazon-ssm-agent.deb \
  https://s3.${var.region}.amazonaws.com/amazon-ssm-${var.region}/latest/debian_amd64/amazon-ssm-agent.deb

dpkg -i /tmp/amazon-ssm-agent.deb

systemctl enable --now amazon-ssm-agent

echo "SSM Agent installation completed."


#############################################################
# 2. START DOCKER
# Docker and Fake Service image are already in Packer AMI
#############################################################

echo "Starting Docker..."

systemctl enable --now docker

# Check local image. Do not pull from Docker Hub.
docker image inspect nicholasjackson/fake-service:v0.23.1


#############################################################
# 3. START CUSTOMER SERVICE
#############################################################

echo "Starting Customer Service..."

# Remove the existing container baked into the Packer AMI
docker rm -f customer-service || true

docker run -d \
  --name customer-service \
  --restart unless-stopped \
  -p 9001:9001 \
  -e NAME=customer \
  -e LISTEN_ADDR=0.0.0.0:9001 \
  -e UPSTREAM_URIS=http://${aws_instance.frontend_private_instance02.private_ip}:9002 \
  nicholasjackson/fake-service:v0.23.1

echo "Customer Service setup completed!"

EOF

  tags = {
    Name        = "${var.frontend_prefix}-private-instance01"
    environment = var.frontend_environment
    Service     = "customer"
  }
}



#############################################################
# FRONTEND PRIVATE INSTANCE 02 - ACCOUNT
# Packer Ubuntu AMI - SSM Agent removed
# Account Service  : Port 9002
# Upstream         : Statement EC2 Port 9003
#############################################################

data "aws_ami" "fe_private_instance2_ami" {
  owners = ["272694330656"]

  filter {
    name   = "image-id"
    values = ["ami-0708e425df2f8f4ad"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}


resource "aws_instance" "frontend_private_instance02" {

  ami           = data.aws_ami.fe_private_instance2_ami.id
  instance_type = var.fe_instance_type
  subnet_id     = aws_subnet.frontend_private_subnet02.id

  iam_instance_profile = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids = [
    aws_security_group.account_sg.id,
    aws_security_group.session_manager_sg.id
  ]

  user_data_replace_on_change = true

  user_data = <<-EOF
#!/bin/bash
set -euxo pipefail

exec > /var/log/user-data.log 2>&1

#############################################################
# 1. INSTALL SSM AGENT FROM S3
#############################################################

echo "Installing SSM Agent..."

wget -O /tmp/amazon-ssm-agent.deb \
  https://s3.${var.region}.amazonaws.com/amazon-ssm-${var.region}/latest/debian_amd64/amazon-ssm-agent.deb

dpkg -i /tmp/amazon-ssm-agent.deb

systemctl enable --now amazon-ssm-agent

echo "SSM Agent installation completed."


#############################################################
# 2. START DOCKER
#############################################################

echo "Starting Docker..."

systemctl enable --now docker

# Check local image. Do not pull from Docker Hub.
docker image inspect nicholasjackson/fake-service:v0.23.1


#############################################################
# 3. START ACCOUNT SERVICE
#############################################################

echo "Starting Account Service..."

# Remove the existing container baked into the Packer AMI
docker rm -f account-service || true

docker run -d \
  --name account-service \
  --restart unless-stopped \
  -p 9002:9002 \
  -e NAME=account \
  -e LISTEN_ADDR=0.0.0.0:9002 \
  -e UPSTREAM_URIS=http://${aws_instance.frontend_private_instance03.private_ip}:9003 \
  nicholasjackson/fake-service:v0.23.1

echo "Account Service setup completed!"

EOF

  tags = {
    Name        = "${var.frontend_prefix}-private-instance02"
    environment = var.frontend_environment
    Service     = "account"
  }
}



#############################################################
# FRONTEND PRIVATE INSTANCE 03 - STATEMENT
# Packer Ubuntu AMI - SSM Agent removed
# Statement Service : Port 9003
# No upstream
#############################################################

data "aws_ami" "fe_private_instance3_ami" {
  owners = ["272694330656"]

  filter {
    name   = "image-id"
    values = ["ami-0d35a6d6671b7672c"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}


resource "aws_instance" "frontend_private_instance03" {

  ami           = data.aws_ami.fe_private_instance3_ami.id
  instance_type = var.fe_instance_type
  subnet_id     = aws_subnet.frontend_private_subnet03.id

  iam_instance_profile = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids = [
    aws_security_group.statement_sg.id,
    aws_security_group.session_manager_sg.id
  ]

  user_data_replace_on_change = true

  user_data = <<-EOF
#!/bin/bash
set -euxo pipefail

exec > /var/log/user-data.log 2>&1

#############################################################
# 1. INSTALL SSM AGENT FROM S3
#############################################################

echo "Installing SSM Agent..."

wget -O /tmp/amazon-ssm-agent.deb \
  https://s3.${var.region}.amazonaws.com/amazon-ssm-${var.region}/latest/debian_amd64/amazon-ssm-agent.deb

dpkg -i /tmp/amazon-ssm-agent.deb

systemctl enable --now amazon-ssm-agent

echo "SSM Agent installation completed."


#############################################################
# 2. START DOCKER
#############################################################

echo "Starting Docker..."

systemctl enable --now docker

# Check local image. Do not pull from Docker Hub.
docker image inspect nicholasjackson/fake-service:v0.23.1


#############################################################
# 3. START STATEMENT SERVICE
#############################################################

echo "Starting Statement Service..."

# Remove the existing container baked into the Packer AMI
docker rm -f statement-service || true

docker run -d \
  --name statement-service \
  --restart unless-stopped \
  -p 9003:9003 \
  -e NAME=statement \
  -e LISTEN_ADDR=0.0.0.0:9003 \
  nicholasjackson/fake-service:v0.23.1

echo "Statement Service setup completed!"

EOF

  tags = {
    Name        = "${var.frontend_prefix}-private-instance03"
    environment = var.frontend_environment
    Service     = "statement"
  }
}

provider "aws" {
  region = "ap-northeast-1"
}

variable "my_ip" {
  description = "IP you will SSH from, like 1.2.3.4/32"
}

# Latest Ubuntu 24.04 image
data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

# 1. VPC
resource "aws_vpc" "Sourendu_VPC" {
  cidr_block = "10.0.0.0/16"
  tags       = { Name = "My_SM_VPC" }
}

# 2. Subnets
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.Sourendu_VPC.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-northeast-1a"
  map_public_ip_on_launch = true
  tags                    = { Name = "sm-public-subnet" }
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.Sourendu_VPC.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "ap-northeast-1a"
  tags              = { Name = "sm-private-subnet" }
}

# 3. Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.Sourendu_VPC.id
  tags   = { Name = "sm-igw" }
}

# 4. NAT Gateway (sits in the public subnet)
resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public.id
  depends_on    = [aws_internet_gateway.igw]
  tags          = { Name = "sm-nat" }
}

# 5. Route tables
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.Sourendu_VPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = { Name = "sm-public-rt" }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.Sourendu_VPC.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = { Name = "sm-private-rt" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# 6. Security groups
resource "aws_security_group" "public" {
  name   = "sm-public-sg"
  vpc_id = aws_vpc.Sourendu_VPC.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "private" {
  name   = "sm-private-sg"
  vpc_id = aws_vpc.Sourendu_VPC.id

  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.public.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 7. EC2 instances
resource "aws_instance" "public" {
  ami                    = data.aws_ssm_parameter.ubuntu.value
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.public.id]
  key_name               = "sm-vm-key"

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = { Name = "sm-public-ec2" }
}

resource "aws_instance" "private" {
  ami                    = data.aws_ssm_parameter.ubuntu.value
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.private.id]
  key_name               = "my-pvt-vm-key"

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = { Name = "sm-private-ec2" }
}

# Show the IPs
output "public_ip" {
  value = aws_instance.public.public_ip
}

output "private_ip" {
  value = aws_instance.private.private_ip
}
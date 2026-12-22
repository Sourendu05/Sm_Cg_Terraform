provider "aws" {
  region = "ap-northeast-1"
}

resource "aws_vpc" "sm_cg_vpc" {
  cidr_block = "10.0.0.0/16"
  instance_tenancy = "default"
  enable_dns_hostnames = "true"
  
  tags = {
    Name = "SM_VPC"
  }
}
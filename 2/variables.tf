variable "region" {
  description = "AWS region"
  default     = "ap-northeast-1"
}

variable "availability_zone" {
  description = "Zone for both subnets"
  default     = "ap-northeast-1a"
}

variable "my_ip" {
  description = "IP you will SSH from, like 1.2.3.4/32"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  default = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  default = "10.0.2.0/24"
}

variable "instance_type" {
  default = "t3.micro"
}

variable "volume_size" {
  description = "Disk size in GB"
  default     = 20
}

variable "public_key_name" {
  default = "sm-vm-key"
}

variable "private_key_name" {
  default = "my-pvt-vm-key"
}
variable "vpc_subnet" {
  default = "10.0.0.0/16"
}

# obtain usable az in current region
data "aws_availability_zones" "available" {
  state = "available"
}


#use local to setup the define
locals {
  env    = "rr"
  region = "ap-southeast-1"

  subnets = {
    "public_1a" = {
      cidr_index = 0, az_index = 0, desc = "Web Layer AZ1"
    }
    "private_1a" = {
      cidr_index = 1, az_index = 0, desc = "App Layer AZ1"
    }
    "db_1a" = {
      cidr_index = 2, az_index = 0, desc = "DB Layer AZ1"
    }

    "public_1b" = {
      cidr_index = 3, az_index = 1, desc = "Web Layer AZ2"
    }
    "private_1b" = {
      cidr_index = 4, az_index = 1, desc = "App Layer AZ2"
    }
    "db_1b" = {
      cidr_index = 5, az_index = 1, desc = "DB Layer AZ2"
    }
  }


  sg_rules = {
    http = {
      port        = 80
      protocol    = "tcp"
      cidr        = "0.0.0.0/0"
      description = "Allow HTTP web traffic"
    }
    https = {
      port        = 443
      protocol    = "tcp"
      cidr        = "0.0.0.0/0"
      description = "Allow HTTPS secure traffic"
    }
    ssh_internal = {
      port        = 22
      protocol    = "tcp"
      cidr        = "10.0.0.0/8" # 只允许内网
      description = "Allow SSH from internal network"
    }
  }

}

#count based on index 
#foreach based on key=value
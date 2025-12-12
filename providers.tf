provider "aws" {
  profile = "admin1"
  region  = local.region
}


#setup version of provider
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }

  required_version = ">= 1.2"
}

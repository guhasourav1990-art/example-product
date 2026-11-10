# Thin environment: only inputs differ between dev, stage and prod. Structure never does.

terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  # State lives in the platform account's bucket for THIS environment (created by the landing zone).
  # Each product gets its own key, so products never touch each other's state.
  backend "s3" {
    bucket       = "acme-stage-tfstate-222222222222"
    key          = "orders/product/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-east-1"

  # The pipeline assumes a role in THIS product account through OIDC. No static keys.
  assume_role {
    role_arn = "arn:aws:iam::555555555555:role/TerraformPipeline"
  }

  default_tags {
    tags = {
      environment = "stage"
      product     = "orders"
      managed-by  = "terraform"
      repo        = "example-product"
    }
  }
}

module "product" {
  source = "../../stack"

  name        = "orders"
  environment = "stage"
  name_suffix = "example"

  # From the platform account's shared VPC outputs. Placeholders.
  vpc_id             = "vpc-0123456789abcdef0"
  private_subnet_ids = ["subnet-aaaa1111", "subnet-bbbb2222", "subnet-cccc3333"]

  kubernetes_version = "1.31"
  node_min           = 2
  node_max           = 4
  node_desired       = 2
  db_instance_class  = "db.t4g.small"
  secret_names       = ["db-password", "api-token"]

  tags = { owner = "orders-team", cost-center = "orders-stage" }
}

output "cluster_name" {
  value = module.product.cluster_name
}

output "database_endpoint" {
  value = module.product.database_endpoint
}

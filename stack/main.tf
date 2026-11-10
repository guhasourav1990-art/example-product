# The whole product, described by calling the platform's central modules.
# Every module is pulled from the central library by an immutable release tag.
# To upgrade: change ?ref= in a pull request, run a plan, read what it says (docs/how-to-pull-a-module.md).

terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}

locals {
  tags = merge(var.tags, { managed-by = "terraform", environment = var.environment, product = var.name })
}

# The product's own Kubernetes cluster. It lives in the product account, inside the shared subnets
# the platform account shares through RAM. The environment's platform hub ArgoCD manages it.
module "cluster" {
  source = "git::https://github.com/guhasourav1990-art/terraform-modules.git//modules/aws/kubernetes-cluster?ref=v0.1.0"

  name               = var.name
  environment        = var.environment
  private_subnet_ids = var.private_subnet_ids
  kubernetes_version = var.kubernetes_version
  node_min           = var.node_min
  node_max           = var.node_max
  node_desired       = var.node_desired
  tags               = local.tags
}

module "storage" {
  source = "git::https://github.com/guhasourav1990-art/terraform-modules.git//modules/aws/object-storage?ref=v0.1.0"

  name          = var.name
  environment   = var.environment
  name_suffix   = var.name_suffix
  force_destroy = var.environment == "dev"
  tags          = local.tags
}

module "queue" {
  source = "git::https://github.com/guhasourav1990-art/terraform-modules.git//modules/aws/queue?ref=v0.1.0"

  name        = var.name
  environment = var.environment
  tags        = local.tags
}

module "database" {
  source = "git::https://github.com/guhasourav1990-art/terraform-modules.git//modules/aws/database?ref=v0.1.0"

  name                       = var.name
  environment                = var.environment
  vpc_id                     = var.vpc_id
  subnet_ids                 = var.private_subnet_ids
  allowed_security_group_ids = var.app_security_group_ids
  instance_class             = var.db_instance_class
  multi_az                   = var.environment == "prod"
  deletion_protection        = var.environment == "prod"
  backup_retention_days      = var.environment == "prod" ? 14 : 7
  tags                       = local.tags
}

module "secrets" {
  source = "git::https://github.com/guhasourav1990-art/terraform-modules.git//modules/aws/secrets?ref=v0.1.0"

  name         = var.name
  environment  = var.environment
  secret_names = var.secret_names
  tags         = local.tags
}

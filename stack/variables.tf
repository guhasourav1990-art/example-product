variable "name" {
  description = "Product name. Used in every resource name and as the product tag."
  type        = string
}

variable "environment" {
  description = "dev, stage or prod."
  type        = string

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be dev, stage or prod."
  }
}

variable "name_suffix" {
  description = "Short unique suffix for globally named resources (the bucket)."
  type        = string
}

variable "vpc_id" {
  description = "Shared VPC id. Copy from the platform account's landing-zone output."
  type        = string
}

variable "private_subnet_ids" {
  description = "Shared private subnet ids. They appear in this account once the platform shares them."
  type        = list(string)
}

variable "kubernetes_version" {
  description = "Kubernetes minor version."
  type        = string
}

variable "node_min" {
  type    = number
  default = 2
}

variable "node_max" {
  type    = number
  default = 4
}

variable "node_desired" {
  type    = number
  default = 2
}

variable "app_security_group_ids" {
  description = "Security groups of the application that may reach the database."
  type        = list(string)
  default     = []
}

variable "db_instance_class" {
  description = "Database size."
  type        = string
  default     = "db.t4g.micro"
}

variable "secret_names" {
  description = "Secret containers to create. Values are written out of band, never in code."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Cost and ownership tags: owner, cost-center."
  type        = map(string)
  default     = {}
}

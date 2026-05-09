variable "project_id"                { type = string }
variable "region"                    { type = string }
variable "cluster_name"              { type = string }
variable "vpc_name"                  { type = string }
variable "subnet_name"               { type = string }
variable "pod_range_name"            { type = string }
variable "service_range_name"        { type = string }
variable "master_ipv4_cidr"          { type = string }
variable "gke_service_account_email" { type = string }

variable "general_pool_node_count" {
  type    = number
  default = 1
}

variable "general_pool_machine_type" {
  type    = string
  default = "e2-medium"
}

variable "system_pool_machine_type" {
  type    = string
  default = "e2-medium"
}

variable "batch_pool_machine_type" {
  type    = string
  default = "e2-medium"
}
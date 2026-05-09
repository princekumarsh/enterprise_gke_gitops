variable "vpc_name"            { type = string }
variable "subnet_name"         { type = string }
variable "subnet_cidr"         { type = string }
variable "region"              { type = string }
variable "pod_range_name"      { type = string }
variable "pod_cidr"            { type = string }
variable "service_range_name"  { type = string }
variable "service_cidr"        { type = string }
variable "ssh_source_ranges" {
  type    = list(string)
  default = ["103.197.75.203/32"]
}
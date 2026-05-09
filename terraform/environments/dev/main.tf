module "iam" {
  source                 = "../../modules/iam"
  project_id             = var.project_id
  gke_service_account_id = "thunder-gke-sa"
}

module "vpc" {
  source             = "../../modules/vpc"
  vpc_name           = "thunder-vpc"
  subnet_name        = "thunder-subnet"
  subnet_cidr        = "10.10.0.0/20"
  region             = var.region
  pod_range_name     = "thunder-pods"
  pod_cidr           = "10.20.0.0/16"
  service_range_name = "thunder-services"
  service_cidr       = "10.30.0.0/20"
}

module "artifact_registry" {
  source                    = "../../modules/artifact-registry"
  region                    = var.region
  repository_id             = "thunder-repo"
  gke_service_account_email = module.iam.gke_service_account_email
}

module "gke" {
  source                    = "../../modules/gke"
  project_id                = var.project_id
  region                    = var.region
  cluster_name              = "thunder-gke"
  vpc_name                  = module.vpc.vpc_name
  subnet_name               = module.vpc.subnet_name
  pod_range_name            = module.vpc.pod_range_name
  service_range_name        = module.vpc.service_range_name
  master_ipv4_cidr          = "172.16.0.0/28"
  gke_service_account_email = module.iam.gke_service_account_email
}
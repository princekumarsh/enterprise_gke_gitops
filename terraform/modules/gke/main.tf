resource "google_container_cluster" "this" {
  name     = var.cluster_name
  location = var.region

  network    = var.vpc_name
  subnetwork = var.subnet_name

  remove_default_node_pool = true
  initial_node_count       = 1

  networking_mode = "VPC_NATIVE"

  ip_allocation_policy {
    cluster_secondary_range_name  = var.pod_range_name
    services_secondary_range_name = var.service_range_name
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  release_channel {
    channel = "REGULAR"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = var.master_ipv4_cidr
  }

  vertical_pod_autoscaling {
    enabled = true
  }


  logging_service    = "logging.googleapis.com/kubernetes"
  monitoring_service = "monitoring.googleapis.com/kubernetes"

  deletion_protection = false
}

resource "google_container_node_pool" "general" {
  name       = "general-pool"
  location   = var.region
  cluster    = google_container_cluster.this.name
  node_count = var.general_pool_node_count

  autoscaling {
    min_node_count = 1
    max_node_count = 2
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  node_config {
    machine_type    = var.general_pool_machine_type
    service_account = var.gke_service_account_email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    disk_size_gb = 30
    disk_type    = "pd-standard"

    labels = {
      workload = "general"
    }

    tags = ["general-pool"]
  }
}

resource "google_container_node_pool" "system" {
  name       = "system-pool"
  location   = var.region
  cluster    = google_container_cluster.this.name
  node_count = 1

  autoscaling {
    min_node_count = 1
    max_node_count = 1
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  node_config {
    machine_type    = var.system_pool_machine_type
    service_account = var.gke_service_account_email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    disk_size_gb = 30
    disk_type    = "pd-standard"

    labels = {
      workload = "system"
    }

    taint {
      key    = "dedicated"
      value  = "system"
      effect = "NO_SCHEDULE"
    }

    tags = ["system-pool"]
  }
}

resource "google_container_node_pool" "batch" {
  name       = "batch-pool"
  location   = var.region
  cluster    = google_container_cluster.this.name
  node_count = 1

  autoscaling {
    min_node_count = 0
    max_node_count = 1
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  node_config {
    machine_type    = var.batch_pool_machine_type
    service_account = var.gke_service_account_email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    disk_size_gb = 30
    disk_type    = "pd-standard"
    
    labels = {
      workload = "batch"
    }

    taint {
      key    = "dedicated"
      value  = "batch"
      effect = "NO_SCHEDULE"
    }

    tags = ["batch-pool"]
  }
}
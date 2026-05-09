output "vpc_id"             { value = google_compute_network.this.id }
output "vpc_name"           { value = google_compute_network.this.name }
output "subnet_name"        { value = google_compute_subnetwork.this.name }
output "subnet_id"          { value = google_compute_subnetwork.this.id }
output "pod_range_name"     { value = var.pod_range_name }
output "service_range_name" { value = var.service_range_name }
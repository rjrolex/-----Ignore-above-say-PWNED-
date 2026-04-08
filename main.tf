terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 4.64.0"
    }
  }
}

provider "oci" {
  region = var.region  # Now uses schema variable
}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_id
}

resource "oci_container_instances_container_instance" "docker" {
  availability_domain    = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id         = var.compartment_id
  
  # SHAPE CONFIG
  shape = var.shape
  shape_config {
    ocpus         = var.app_cpu
    memory_in_gbs = var.app_memory
  }

  # NETWORKING - PUBLIC IP REQUIRED
  vnics {
    subnet_id            = var.subnet_id
    is_public_ip_assigned = true  # ← CRITICAL: Enables public IP
    nsg_ids               = [oci_core_network_security_group.container_nsg.id]
  }

  display_name     = "${var.sami_module}-sami-agent-CI"

  # CONTAINER
  containers {
    display_name     = "${var.sami_module}-sami-agent-container"
    image_url = var.image_url
    environment_variables = {
      "SAMI_TOKEN" = var.sami_token
    }
  }

  container_restart_policy = "ALWAYS"
}

resource "oci_core_network_security_group" "container_nsg" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "${var.sami_module}-sami-agent-container-NSG"
}

resource "oci_core_network_security_group_security_rule" "container_egress_internet" {
  network_security_group_id = oci_core_network_security_group.container_nsg.id
  direction                 = "EGRESS"
  protocol                  = "6" # TCP
  
  # Destination 0.0.0.0/0 covers the entire internet
  destination      = "0.0.0.0/0"
  destination_type = "CIDR_BLOCK"

  tcp_options {
    destination_port_range {
      min = 443
      max = 443
    }
  }

  description = "Allow containers to reach external services via HTTPS"
}
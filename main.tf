provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 9.15"
    }
  }
}

data "oci_core_images" "ubuntu_linux" {
  compartment_id           = var.compartment_ocid
  operating_system         = var.operating_system
  operating_system_version = var.operating_system_version
  shape                    = var.instance_shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

locals {
  cloud_init_script = <<-EOF
    #!/usr/bin/env bash
    set -euo pipefail

    DATE=$(date +%Y%m%d)
    iptables -L > "/home/ubuntu/iptables-$DATE.bak"
    iptables -D INPUT -j REJECT --reject-with icmp-host-prohibited 2>/dev/null || true
    iptables -D FORWARD -j REJECT --reject-with icmp-host-prohibited 2>/dev/null || true
    iptables-save > /etc/iptables/rules.v4

    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get -y upgrade
    apt-get install -y ca-certificates curl gnupg iputils-ping bind9-dnsutils htop iperf3

    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
    . /etc/os-release
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $VERSION_CODENAME stable" > /etc/apt/sources.list.d/docker.list

    apt-get update
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    usermod -aG docker ubuntu
  EOF
}

resource "oci_core_instance" "atlas_instance" {
  count               = var.num_instances
  availability_domain = data.oci_identity_availability_domain.ad.name
  compartment_id      = var.compartment_ocid
  display_name        = format("%s${count.index}", replace(title(var.instance_name), "/\\s/", ""))
  shape               = var.instance_shape

  shape_config {
    ocpus         = var.instance_ocpus
    memory_in_gbs = var.instance_shape_config_memory_in_gbs
  }

  create_vnic_details {
    subnet_id                 = oci_core_subnet.atlas_subnet.id
    display_name              = format("%sVNIC", replace(title(var.instance_name), "/\\s/", ""))
    assign_public_ip          = true
    assign_private_dns_record = true
    assign_ipv6ip             = true
    hostname_label            = format("%s${count.index}", lower(replace(var.instance_name, "/\\s/", "")))
  }

  source_details {
    source_type             = var.instance_source_type
    source_id               = data.oci_core_images.ubuntu_linux.images[0].id
    boot_volume_size_in_gbs = var.boot_volume_size_in_gbs
  }

  metadata = merge(
    {
      ssh_authorized_keys = var.ssh_public_keys
    },
    var.auto_iptables ? {
      user_data = base64encode(local.cloud_init_script)
    } : {}
  )

  timeouts {
    create = "60m"
  }
}

# # Criar o segundo volume (disco adicional) de 190GB
# resource "oci_core_volume" "data_volume" {
#   count               = var.num_instances
#   availability_domain = data.oci_identity_availability_domain.ad.name
#   compartment_id      = var.compartment_ocid
#   display_name        = "persistent-volume"
#   size_in_gbs         = 50
# }

# # Anexar o segundo volume à instância
# resource "oci_core_volume_attachment" "data_volume_attachment" {
#   count           = var.num_instances
#   attachment_type = "paravirtualized" # Ou "iscsi" dependendo da sua preferência
#   instance_id     = oci_core_instance.atlas_instance[count.index].id
#   volume_id       = oci_core_volume.data_volume[count.index].id
#   device          = "/dev/oracleoci/oraclevdb" # Nome do dispositivo no sistema
#   display_name    = "data-volume-attachment"
# }

data "oci_core_instance_devices" "atlas_instance_devices" {
  count       = var.num_instances
  instance_id = oci_core_instance.atlas_instance[count.index].id
}

output "instance_private_ips" {
  value = oci_core_instance.atlas_instance[*].private_ip
}

output "instance_public_ips" {
  value = oci_core_instance.atlas_instance[*].public_ip
}

# output "instance_public_ipv6s" {
#   value = oci_core_instance.atlas_instance[*].ipv6_address
# }

output "boot_volume_ids" {
  value = oci_core_instance.atlas_instance[*].boot_volume_id
}

# output "instance_devices" {
#   value = data.oci_core_instance_devices.atlas_instance_devices[*].devices
# }

resource "oci_core_vcn" "atlas_vcn" {
  cidr_block     = "10.1.0.0/16"
  compartment_id = var.compartment_ocid
  display_name   = format("%sVCN", replace(title(var.instance_name), "/\\s/", ""))
  dns_label      = format("%svcn", lower(replace(var.instance_name, "/\\s/", "")))
  is_ipv6enabled = true
}

resource "oci_core_default_security_list" "atlas_security_list" {
  compartment_id = var.compartment_ocid
  #display_name   = format("%sSecurityList", replace(title(var.instance_name), "/\\s/", ""))
  manage_default_resource_id = oci_core_vcn.atlas_vcn.default_security_list_id

  # Allow outbound traffic on all ports for all protocols
  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
    stateless   = false
  }

  egress_security_rules {
    destination = "::/0"
    protocol    = "all"
    stateless   = false
  }

  # Allow inbound traffic on all ports for all protocols
  ingress_security_rules {
    protocol  = "all"
    source    = "0.0.0.0/0"
    stateless = false
  }

  ingress_security_rules {
    protocol  = "all"
    source    = "::/0"
    stateless = false
  }

  # Allow inbound icmp traffic of a specific type
  ingress_security_rules {
    protocol  = 1
    source    = "0.0.0.0/0"
    stateless = false

    icmp_options {
      type = 3
      code = 4
    }
  }
}

resource "oci_core_internet_gateway" "atlas_internet_gateway" {
  compartment_id = var.compartment_ocid
  display_name   = format("%sIGW", replace(title(var.instance_name), "/\\s/", ""))
  vcn_id         = oci_core_vcn.atlas_vcn.id
}

resource "oci_core_default_route_table" "default_route_table" {
  manage_default_resource_id = oci_core_vcn.atlas_vcn.default_route_table_id
  display_name               = "DefaultRouteTable"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.atlas_internet_gateway.id
  }

  route_rules {
    destination       = "::/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.atlas_internet_gateway.id
  }
}

resource "oci_core_subnet" "atlas_subnet" {
  availability_domain = data.oci_identity_availability_domain.ad.name
  cidr_block          = "10.1.20.0/24"
  display_name        = format("%sSubnet", replace(title(var.instance_name), "/\\s/", ""))
  dns_label           = format("%ssubnet", lower(replace(var.instance_name, "/\\s/", "")))
  compartment_id      = var.compartment_ocid
  vcn_id              = oci_core_vcn.atlas_vcn.id
  route_table_id      = oci_core_vcn.atlas_vcn.default_route_table_id
  dhcp_options_id     = oci_core_vcn.atlas_vcn.default_dhcp_options_id
  ipv6cidr_block      = cidrsubnet(oci_core_vcn.atlas_vcn.ipv6cidr_blocks[0], 8, 0)
}

data "oci_identity_availability_domain" "ad" {
  compartment_id = var.tenancy_ocid
  ad_number      = var.availability_domain
}

output "vcn_ipv6_cidr_blocks" {
  value = oci_core_vcn.atlas_vcn.ipv6cidr_blocks
}

variable "fingerprint" {
  description = "Fingerprint of OCI API private key"
  type        = string
  sensitive   = true
}

variable "private_key_path" {
  description = "Path to OCI API private key used"
  type        = string
}

variable "region" {
  description = "The OCI region where resources will be created"
  type        = string
}

variable "tenancy_ocid" {
  description = "Tenancy OCID where to create the resources"
  type        = string
}

variable "user_ocid" {
  description = "OCID of user that OpenTofu will use to create the resources"
  type        = string
}

variable "compartment_ocid" {
  description = "Compartment OCID where to create all resources"
  type        = string
}

variable "instance_name" {
  description = "Name of the instance."
  type        = string
}

variable "operating_system" {
  default     = "Canonical Ubuntu"
  description = "Operating system name for the compute instance image."
  type        = string
}

variable "operating_system_version" {
  default     = "24.04 Minimal aarch64"
  description = "Operating system version for the compute instance image (e.g., '24.04 Minimal aarch64' or '26.04 Minimal aarch64' when available in your OCI region)."
  type        = string
}

variable "ssh_public_keys" {
  default     = null
  description = "Public SSH keys to be included in the ~/.ssh/authorized_keys file for the default user on the instance."
  type        = string
}

variable "auto_iptables" {
  default     = false
  description = "Automatically configure iptables, base packages, and Docker Engine via cloud-init on instance boot."
  type        = bool
}

variable "num_instances" {
  default     = 1
  description = "Number of instances to create."
  type        = number
}

variable "availability_domain" {
  default     = 3
  description = "Availability Domain number of the instance."
  type        = number
}

variable "instance_shape" {
  default     = "VM.Standard.A1.Flex"
  description = "The shape of an instance."
  type        = string
}

variable "instance_ocpus" {
  default     = 1
  description = "Number of OCPUs."
  type        = number
}

variable "instance_shape_config_memory_in_gbs" {
  default     = 6
  description = "Amount of Memory (GB)."
  type        = number
}

variable "instance_source_type" {
  default     = "image"
  description = "The source type for the instance."
  type        = string
}

variable "boot_volume_size_in_gbs" {
  default     = 200
  description = "Boot volume size in GBs."
  type        = number
}

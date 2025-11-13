variable "tenancy_ocid" {
  description = "OCID of the tenancy"
  type        = string
}

variable "compartment_id" {
  description = "OCID of the compartment"
  type        = string
}

variable "create_instance" {
  description = "Whether to create compute instance"
  type        = bool
  default     = false
}

variable "instance_name" {
  description = "Name of the compute instance"
  type        = string
  default     = ""
}

variable "instance_shape" {
  description = "Shape of the compute instance"
  type        = string
  default     = "VM.Standard.E4.Flex"
}

variable "instance_os" {
  description = "Operating system"
  type        = string
  default     = "Oracle Linux"
}

variable "instance_os_version" {
  description = "Operating system version"
  type        = string
  default     = "8"
}

variable "subnet_id" {
  description = "OCID of the subnet"
  type        = string
  default     = ""
}

variable "assign_public_ip" {
  description = "Whether to assign public IP"
  type        = bool
  default     = true
}

variable "hostname_label" {
  description = "Hostname label"
  type        = string
  default     = ""
}

variable "availability_domain_index" {
  description = "Index of availability domain (0, 1, or 2)"
  type        = number
  default     = 0
}

variable "ssh_public_key" {
  description = "SSH public key"
  type        = string
  default     = ""
}

variable "user_data" {
  description = "User data script"
  type        = string
  default     = ""
}

variable "create_block_volume" {
  description = "Whether to create block volume"
  type        = bool
  default     = false
}

variable "block_volume_name" {
  description = "Name of the block volume"
  type        = string
  default     = ""
}

variable "block_volume_size" {
  description = "Size of block volume in GB"
  type        = number
  default     = 100
}

variable "block_volume_vpus_per_gb" {
  description = "VPUs per GB for block volume"
  type        = number
  default     = 10
}

variable "create_load_balancer" {
  description = "Whether to create load balancer"
  type        = bool
  default     = false
}

variable "load_balancer_name" {
  description = "Name of the load balancer"
  type        = string
  default     = ""
}

variable "load_balancer_shape" {
  description = "Shape of the load balancer"
  type        = string
  default     = "flexible"
}

variable "load_balancer_is_private" {
  description = "Whether load balancer is private"
  type        = bool
  default     = false
}

variable "load_balancer_subnet_ids" {
  description = "List of subnet OCIDs for load balancer"
  type        = list(string)
  default     = []
}

variable "create_backend_set" {
  description = "Whether to create backend set"
  type        = bool
  default     = false
}

variable "backend_set_name" {
  description = "Name of the backend set"
  type        = string
  default     = "backend-set-1"
}

variable "backend_set_policy" {
  description = "Load balancing policy"
  type        = string
  default     = "ROUND_ROBIN"
}

variable "health_check_protocol" {
  description = "Health check protocol"
  type        = string
  default     = "HTTP"
}

variable "health_check_port" {
  description = "Health check port"
  type        = number
  default     = 80
}

variable "health_check_url_path" {
  description = "Health check URL path"
  type        = string
  default     = "/"
}

variable "health_check_interval" {
  description = "Health check interval in milliseconds"
  type        = number
  default     = 10000
}

variable "health_check_timeout" {
  description = "Health check timeout in milliseconds"
  type        = number
  default     = 3000
}

variable "health_check_retries" {
  description = "Number of health check retries"
  type        = number
  default     = 3
}

variable "create_listener" {
  description = "Whether to create listener"
  type        = bool
  default     = false
}

variable "listener_name" {
  description = "Name of the listener"
  type        = string
  default     = "listener-1"
}

variable "listener_port" {
  description = "Listener port"
  type        = number
  default     = 80
}

variable "listener_protocol" {
  description = "Listener protocol"
  type        = string
  default     = "HTTP"
}

variable "freeform_tags" {
  description = "Freeform tags"
  type        = map(string)
  default     = {}
}


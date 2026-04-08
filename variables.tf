variable "compartment_id" { type = string }
variable "vcn_id" { type = string }
variable "subnet_id" { type = string }

variable "shape" { 
  type = string 
  default = "CI.Standard.E4.Flex"
}
variable "image_url" {  # ← CRITICAL: Must match main.tf
  type = string
}

variable "region" { 
  type = string 
  default = "us-ashburn-1" 
}

variable "app_cpu" {
  type    = number
  default = 1
}

variable "app_memory" {
  type    = number
  default = 2
}

variable "sami_token" {
  type        = string
  description = "Provide Your Sami Token"
  default     = "default_value"
}

variable "sami_module" {
  type        = string
  description = "Module name"
}

variable "enable-ingress-nginx" {
  description = "Should deploy nginx ingress controller"
  type        = bool
  default     = true
}

variable "enable-cert-manager" {
  description = "Should deploy cert manager"
  type        = bool
  default     = false
}

variable "enable-monitoring" {
  description = "Should enable monitoring"
  type        = bool
  default     = false
}

variable "enable-argo-cd" {
  description = "Should enable argo cd"
  type        = bool
  default     = false
}

variable "enable-sealed-secrets" {
  description = "Should enable sealed secrets"
  type        = bool
  default     = false
}

variable "enable-seaweedfs" {
  description = "Should enable seaweedfs"
  type        = bool
  default     = false
}

variable "enable-nessi" {
  description = "Should enable nessi"
  type        = bool
  default     = false
}

variable "enable-polaris" {
  description = "Should enable polaris"
  type        = bool
  default     = false
}

variable "enable-army-knife" {
  description = "Should enable army knife"
  type        = bool
  default     = true
}

variable "number_kafka_brokers" {
  description = "Number of brokers"
  type        = number
  default     = "3"
}

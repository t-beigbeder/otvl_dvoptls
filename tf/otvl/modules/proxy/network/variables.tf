# ---------------------------------------------------------------------------------------------------------------------
# REQUIRED PARAMETERS
# You must provide a value for each of these parameters.
# ---------------------------------------------------------------------------------------------------------------------
variable "priv_net_name" {
  description = "The name of the private network"
  type        = string
}
variable "proxy_sg_name" {
  description = "The security group name for external access"
  type        = string
}
variable "proxy_port" {
  description = "The HTTPS port of proxy"
  type        = number
}
variable "proxy_ssh_exposed" {
  description = "does the proxy server expose SSH"
  type        = bool
}

# ---------------------------------------------------------------------------------------------------------------------
# REQUIRED PARAMETERS
# You must provide a value for each of these parameters.
# ---------------------------------------------------------------------------------------------------------------------
variable "priv_net_id" {
  description = "The private network id"
  type        = string
}
variable "priv_subnet_id" {
  description = "The private subnet id"
  type        = string
}
variable "proxy_sg_id" {
  description = "proxy sg id"
  type        = string
}
variable "ssh_key_name" {
  description = "The SSH key name to store the ssh_pub public key"
  type        = string
}
variable "ssh_pub" {
  description = "The SSH public key to authorize in created instances"
  type        = string
}
variable "dot_repo" {
  description = "Git repo devopstools"
  type        = string
}
variable "dot_branch" {
  description = "Git branch devopstools"
  type        = string
}
variable "proxy_port" {
  description = "The HTTPS port of proxy"
  type        = number
}
variable "instance_attrs" {
  description = "Attributes for instance to create"
  type = object({
    name        = string
    groups      = string
    otvl_meta   = string
    image_name  = string
    flavor_name = string
    ip_address  = string
  })
}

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
variable "external_sg_id" {
  description = "external sg id"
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
variable "instances_attrs" {
  description = "Attributes for instances to create"
  type = list(object({
    name            = string
    groups          = string
    otvl_meta       = string
    image_name      = string
    flavor_name     = string
    ip_address      = string
    is_sync_server  = optional(bool, false)
    has_add_storage = optional(bool, false)
    add_disk_size   = optional(number, 0)
    user_data       = string
  }))
}

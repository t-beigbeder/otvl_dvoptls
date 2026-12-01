terraform {
  required_providers {
    openstack = {
      source = "terraform-provider-openstack/openstack"
    }
  }
}

locals {
  user_data = base64encode(templatefile(
    "${path.module}/cloud-config.tftpl", {
      tf_loc_hostname   = var.instance_attrs.name,
      tf_dot_repo       = var.dot_repo
      tf_dot_branch     = var.dot_branch
      tf_install_env    = ""
      tf_prik           = ""
      tf_proxy_hostname = ""
      tf_proxy_port     = var.proxy_port
      tf_proxy_cert     = indent(6, file("${path.root}/secrets/certs/pocproxy7-cert.pem"))
      tf_proxy_key      = indent(6, file("${path.root}/secrets/certs/pocproxy7-key.pem"))
      tf_cca_cert       = indent(6, file("${path.root}/secrets/certs/poccca-cert.pem"))
      tf_proxy_age_tids = indent(6, file("${path.root}/secrets/hosts/pocproxy7/files/age_tids"))
  }))
}
module "instances" {
  source          = "../../../../modules/instances"
  priv_net_id     = var.priv_net_id
  priv_subnet_id  = var.priv_subnet_id
  external_sg_id  = var.proxy_sg_id
  ssh_key_name    = var.ssh_key_name
  ssh_pub         = var.ssh_pub
  instances_attrs = [merge(var.instance_attrs, { user_data : local.user_data })]
}

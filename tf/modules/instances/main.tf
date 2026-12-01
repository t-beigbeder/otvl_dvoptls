terraform {
  required_providers {
    openstack = {
      source = "terraform-provider-openstack/openstack"
    }
  }
}

resource "openstack_compute_keypair_v2" "this" {
  name       = var.ssh_key_name
  public_key = var.ssh_pub
}

resource "openstack_networking_port_v2" "this" {
  count      = length(var.instances_attrs)
  network_id = var.priv_net_id
  security_group_ids = [
    var.external_sg_id
  ]
  fixed_ip {
    subnet_id  = var.priv_subnet_id
    ip_address = var.instances_attrs[count.index].ip_address
  }
  admin_state_up = "true"
}

resource "openstack_compute_instance_v2" "instances" {
  count           = length(var.instances_attrs)
  name            = var.instances_attrs[count.index].name
  image_name      = var.instances_attrs[count.index].image_name
  flavor_name     = var.instances_attrs[count.index].flavor_name
  key_pair        = openstack_compute_keypair_v2.this.name
  user_data       = var.instances_attrs[count.index].user_data
  security_groups = []
  network {
    port = openstack_networking_port_v2.this[count.index].id
  }
  metadata = {
    "groups"    = var.instances_attrs[count.index].groups
    "otvl_meta" = var.instances_attrs[count.index].otvl_meta
  }
  lifecycle {
    ignore_changes = [security_groups]
  }
  depends_on = [openstack_compute_keypair_v2.this]
}

locals {
  adds_instances_indexes = [for ii, ia in var.instances_attrs : ii if ia.has_add_storage]
}

resource "openstack_blockstorage_volume_v3" "volumes" {
  count = length(local.adds_instances_indexes)
  name  = var.instances_attrs[local.adds_instances_indexes[count.index]].name
  size  = var.instances_attrs[local.adds_instances_indexes[count.index]].add_disk_size
  lifecycle {
    prevent_destroy = true
  }
}

resource "openstack_compute_volume_attach_v2" "volatts" {
  count       = length(local.adds_instances_indexes)
  instance_id = openstack_compute_instance_v2.instances[local.adds_instances_indexes[count.index]].id
  volume_id   = openstack_blockstorage_volume_v3.volumes[count.index].id
}
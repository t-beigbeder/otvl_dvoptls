output "priv_net_id" {
  value       = data.openstack_networking_network_v2.priv_net.id
  description = "The private network id"
}

output "priv_subnet_id" {
  value       = data.openstack_networking_subnet_v2.priv_subnet.id
  description = "The private subnet id"
}

output "proxy_sg_id" {
  value       = openstack_networking_secgroup_v2.ext.id
  description = "The proxy sg id"
}

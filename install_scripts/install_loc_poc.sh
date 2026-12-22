#!/bin/sh

## pre
rp=`realpath $0`
sd=`dirname $rp`
. $sd/locenv
## endpre

vrrd=`realpath $sd/..`
vlrrd=`realpath $vrrd/lops_repo`

gen_dt_secrets() {
  export PYTHONPATH=$vrrd/pyaes/src
  for sf in *.enc.yaml ; do
    sv=`basename $sf .enc.yaml`
    sops -d $sf | $vrrd/pyaes/venv/bin/python -m pyaes -e -t dtsecrets/$sv.token -i - -o dtsecrets/$sv.yaml.enc
    if [ $? -ne 0 ] ; then return 1 ; fi
  done
}

launch_poc_proxy() {
  log launch_poc_proxy
  cd $vlrrd/tf/poc
  gen_dt_secrets
  if [ $? -ne 0 ] ; then
    err "error generating deploy time secrets"
    return 1
  fi
  tofu apply -auto-approve
}

assoc_float_ip_to_proxy() {
  log assoc_float_ip_to_proxy
  cmd openstack server add floating ip $PXS $FIP
  if [ $? -ne 0 ] ; then return 1 ; fi
  cmd ssh-keygen -f '/home/guest/.ssh/known_hosts' -R "$FIP"
}

destroy_poc_proxy() {
  log destroy_poc_proxy
  cd $vlrrd/tf/poc
  cmd tofu destroy -exclude module.compute.openstack_blockstorage_volume_v3.volumes
}

log $0 starting
. $HOME/.osenvrc
. $vlrrd/tf/poc/install_loc.rc
log "floating IP $FIP for proxy server $PXS"
icmd "launch poc servers" launch_poc_proxy n
icmd "associate floating IP $FIP to proxy server $PXS" assoc_float_ip_to_proxy n
icmd "destroy poc servers" destroy_poc_proxy n

log $0 stopping

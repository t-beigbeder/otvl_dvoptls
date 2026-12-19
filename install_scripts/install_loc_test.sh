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

launch_test_proxy() {
  log launch_test_proxy
  cd $vlrrd/tf/otvl/test/proxy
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

log $0 starting
. $HOME/.osenvrc
FIP="51.255.153.15"
PXS="poc-proxy"
icmd "launch poc proxy server" launch_test_proxy n
icmd "associate floating IP $FIP to proxy server $PXS" assoc_float_ip_to_proxy n
log $0 stopping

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
  cd $vlrrd/tf/poc/proxy
  gen_dt_secrets
  if [ $? -ne 0 ] ; then
    err "error generating deploy time secrets"
    return 1
  fi
  tofu apply # -auto-approve
  tofu output -json ipv4s
  vipv4s=`tofu output -json ipv4s | sed -e 's/.//' | sed -e 's/.$//' | sed -e 's/"//g'| sed -e 's/,/ /'`
  for vip in $vipv4s ; do
    if [ -z "`echo $vip | fgrep 172.`" ] ; then
      vip4=$vip
      break
    fi
  done
  if [ -z "$vip4" ] ; then
    err "no IPv4 found"
    return 1
  fi
  cat /etc/hosts | sed "s/.*pocvlts.otvl.org/${vip4} pocvlts.otvl.org/" > /tmp/t.$$
  sudo su - -c bash -c "cp /tmp/t.$$ /etc/hosts"
  grep $vip4 /etc/hosts
  loop "test vault server first start" "wait_poc_vlts_1st" 10
  log wait for unsecure server shutdown
  cmd sleep 2
  loop "test vault server restart" "wait_poc_vlts_rst" 10
}

wait_poc_vlts_1st() {
  log wait_poc_vlts_1st
  cmd curl -k -I https://pocvlts.otvl.org:9443/healthcheck --retry 3 --connect-timeout 1
  if [ $? -ne 0 ] ; then return 1 ; fi
  cmd curl -k --data-binary @$vrrd/dvoptls/secrets/poc/pki_pf https://pocvlts.otvl.org:9443/ssl_keyfile_password
}

wait_poc_vlts_rst() {
  log wait_poc_vlts_rst
  cd $vrrd/vault_server
  vpf=$vrrd/dvoptls/secrets/poc/va_pf
  pkd=$vrrd/dvoptls/pki/test
  lrd=$vrrd/lops_repo
  vopts="--server pocvlts.otvl.org --creds-file $vpf -c $pkd/cli.otvl.c.pem -k $pkd/cli.otvl.k.pem --cas $pkd/fca.otvl.c.pem --force-host --secrets-dir $lrd/vlts_secrets/otvl/test"
  PYTHONPATH=src cmd venv/bin/python -m provisioner $vopts --hosts dummy
}

provision_test_vlts() {
  log provision_test_vlts
  cd $vrrd/vault_server
  vpf=$vrrd/dvoptls/secrets/poc/va_pf
  pkd=$vrrd/dvoptls/pki/test
  lrd=$vrrd/lops_repo
  vlh=`ls $lrd/vlts_secrets/otvl/test | sed -e 's/.enc.yaml//'`
  vopts="--server pocvlts.otvl.org --creds-file $vpf -c $pkd/cli.otvl.c.pem -k $pkd/cli.otvl.k.pem --cas $pkd/fca.otvl.c.pem --force-host --secrets-dir $lrd/vlts_secrets/otvl/test"
  PYTHONPATH=src cmd venv/bin/python -m provisioner $vopts --hosts $vlh
}

launch_test_k3sm() {
  log launch_test_k3sm
  cd $vlrrd/tf/otvl/poc/vlts
  vipv4s=`tofu output -json ipv4s | sed -e 's/.//' | sed -e 's/.$//' | sed -e 's/"//g'| sed -e 's/,/ /'`
  cd $vlrrd/tf/otvl/poc/k3sm
  vaa="-auto-approve"
  #vaa=
  cmd tofu apply $vaa -var vlts_hostname=$vipv4s
}

reset_ovh_dns() {
  log reset_ovh_dns
  cd $vrrd/ovh_dns
  PYTHONPATH=src cmd venv/bin/python -m ovh_dns -i $INGRESS --ip 0.0.0.0
}

set_ovh_dns() {
  log set_ovh_dns
  cd $vlrrd/tf/otvl/poc/k3sm
  vip=`tofu output -json ipv4s | jq .[1][0] | sed -e 's="==g'`
  cd $vrrd/ovh_dns
  PYTHONPATH=src cmd venv/bin/python -m ovh_dns -i $INGRESS --ip $vip
}

launch_test_k3sa() {
  log launch_test_k3sa
  cd $vlrrd/tf/otvl/poc/vlts
  vipv4s=`tofu output -json ipv4s | sed -e 's/.//' | sed -e 's/.$//' | sed -e 's/"//g'| sed -e 's/,/ /'`
  cd $vlrrd/tf/otvl/poc/k3sa
  vaa="-auto-approve"
  #vaa=
  cmd tofu apply $vaa -var vlts_hostname=$vipv4s
}

destroy_test_k3sa() {
  log destroy_test_k3sa
  cd $vlrrd/tf/otvl/poc/vlts
  vipv4s=`tofu output -json ipv4s | sed -e 's/.//' | sed -e 's/.$//' | sed -e 's/"//g'| sed -e 's/,/ /'`
  cd $vlrrd/tf/otvl/poc/k3sa
  cmd tofu destroy -exclude module.compute.module.instances.openstack_blockstorage_volume_v3.volumes -var vlts_hostname=$vipv4s
}

destroy_test_k3sm() {
  log destroy_test_k3sm
  cd $vlrrd/tf/otvl/poc/vlts
  vipv4s=`tofu output -json ipv4s | sed -e 's/.//' | sed -e 's/.$//' | sed -e 's/"//g'| sed -e 's/,/ /'`
  cd $vlrrd/tf/otvl/poc/k3sm
  cmd tofu destroy -exclude module.compute.module.instances.openstack_blockstorage_volume_v3.volumes -var vlts_hostname=$vipv4s
}

destroy_test_vlts() {
  log destroy_test_vlts
  cd $vlrrd/tf/otvl/poc/vlts
  tofu destroy
}

log $0 starting
. $HOME/.osenvrc
INGRESS="t-ctr t-alt-ctr t-alt-ctr-bis t-cs t-csg t-cs-bis t-cs-ter t-blog t-adq t-pdp t-rook-ceph t-awfs m-lbs"
icmd "launch poc proxy server" launch_poc_proxy n
log $0 that is enough for today
exit 0
icmd "provision test secrets" provision_test_vlts n
icmd "launch test k3sm" launch_test_k3sm n
icmd "set OVH DNS for $INGRESS" set_ovh_dns n
icmd "launch test k3sa" launch_test_k3sa n
icmd "destroy test k3sa" destroy_test_k3sa n
icmd "destroy test k3sm" destroy_test_k3sm n
icmd "destroy test vault server" destroy_test_vlts n
icmd "reset OVH DNS for $INGRESS" reset_ovh_dns n

log $0 stopping

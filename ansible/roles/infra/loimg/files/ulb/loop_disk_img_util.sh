disp() {
    echo >&2 "$@"
}

log() {
    disp "`date -Iseconds`" "$@"
}

err() {
    disp "`date -Iseconds`" "ERROR:" "$@"
}

fat() {
    disp "`date -Iseconds`" "ERROR:" "$@"
    exit 1
}

cmd() {
    log running "$@"
    "$@"
    st=$?
    if [ $st -ne 0 ] ; then
      err "running" "$@" "failed"
    fi
    return $st
}

get_data_disk() {
  lsblk -P -o NAME,TYPE | fgrep disk | while read tdk ; do
    tdv=`echo $tdk | sed -e 's/NAME..//' | sed -e 's/. TYPE=.*$//'`
    # tct=`lsblk -P -o NAME,TYPE,MOUNTPOINT | fgrep ${tdv} | wc -l`
    trt=`lsblk -P -o NAME,TYPE,MOUNTPOINT | fgrep ${tdv} | grep MOUNTPOINT=\"/\"`
    if [ -z "$trt" ] ; then
      echo $tdv
      return
    fi
    # if some mountpoint on sda, will get 'NAME="sda1" TYPE="part" MOUNTPOINT="/"'
  done
}

wait_for_data_disk() {
    vdk=
    vout=$1
    while [ -z "$vdk" ] ; do
    vdk=`get_data_disk`
    if [ -z "$vdk" ] ; then
        log wait_for_data_disk "no data disk detected, sleeping 30s"
        sleep 30
    fi
    log wait_for_data_disk $vdk
    done
    echo $vdk > $vout
    return
}

run_parted() {
  vout=$1
  vdk=`cat $vout`
  if [ "`lsblk -P -o NAME | grep $vdk | wc -l`" != "1" ] ; then
    return 0
  fi
  cmd parted -s /dev/${vdk} mklabel msdos && \
  cmd parted -s -a optimal /dev/${vdk} mkpart primary ext4 0% 100% && \
  cmd sleep 1 && \
  true
  return $?
}

run_mkfs() {
  vout=$1
  vdk=`cat $vout`
  if [ "`lsblk -fP -o NAME,FSTYPE | grep ${vdk}1 | grep ext4`" != "" ] ; then
    return 0
  fi
  cmd mkfs.ext4 /dev/${vdk}1 && \
  cmd systemctl daemon-reload && \
  true
  return $?
}

upd_fstab_and_mount() {
    vout=$1
    vdk=`cat $vout`
    if [ "`grep " /$vmdir " /etc/fstab`" != "" ] ; then
      return 0
    fi
    vuid=`blkid -o value /dev/${vdk}1 | head -1`
    echo "UUID=$vuid /$vmdir ext4 defaults 0 0" >> /etc/fstab && \
    cmd systemctl daemon-reload && \
    cmd mount /$vmdir && \
    true
    return $?
}

create_loi() {
    vloi=$1
    vnbg=$2
    if [ -f /$vmdir/$vloi ] ; then
        log create_loi: /$vmdir/$vloi already created
        return 0
    fi
    cmd time dd if=/dev/zero of=/$vmdir/$vloi bs=1G count=$vnbg && \
    cmd time mkfs.ext4 -q -b 1024 -i 1024 -I 128 /$vmdir/$vloi && \
    true
    vst=$?
    if [ $vst -ne 0 ] ; then rm -f /$vmdir/$vloi ; fi
    return $vst
}

declare_loi() {
    vloi=$1
    vnbg=$2
    vmnt=$3
    if [ "`grep "/$vmdir/$vloi $vmnt" /etc/fstab`" ] ; then
        log declare_loi: mount $vmt already declared in /etc/fstab
        return 0
    fi
    echo "/$vmdir/$vloi $vmnt auto loop 0 0" >> /etc/fstab && \
    cmd mkdir -p $vmnt && \
    cmd systemctl daemon-reload && \
    true
}

mount_loi() {
    vloi=$1
    vnbg=$2
    vmnt=$3
    cmd findmnt $vmnt
    if [ $? -eq 0 ] ; then
        log mount_loi: mount $vmnt already done
        return 0
    fi
    cmd mount $vmnt
}

vout=/tmp/out$$.txt
vmdir=data_loi
log $0 starting $*
vloi=$1
vnbg=$2
vmnt=$3
if [ -z "$vloi" -o -z "$vnbg" -o -z "$vmnt" ] ; then
    err usage: $0 loopback_image giga_number image_mount
    return 1
fi
cmd wait_for_data_disk $vout && \
cmd run_parted $vout && \
cmd run_mkfs $vout && \
cmd mkdir -p /$vmdir && \
cmd upd_fstab_and_mount $vout && \
cmd create_loi $* && \
cmd declare_loi $* && \
cmd mount_loi $* && \
true || fat $0 failed
log $0 stopping
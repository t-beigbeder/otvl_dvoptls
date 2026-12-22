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
    log running "$@"
    vdk=
    while [ -z "$vdk" ] ; do
    vdk=`get_data_disk`
    if [ -z "$vdk" ] ; then
        log $0 "no data disk detected, sleeping 30s"
        sleep 30
    fi
    log $0 $vdk
    done
}

log $0 start
cmd wait_for_data_disk
log $0 done
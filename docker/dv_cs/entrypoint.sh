#!/bin/sh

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

set -eu
cd $HOME
if [ ! -f .bashrc ] ; then
    cp /etc/skel/.bashrc .bashrc
fi
cmd ls -l .config/code-server/config.yaml || true
cmd cat .config/code-server/config.yaml || true

exec "$@"
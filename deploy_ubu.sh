#!/bin/bash

#$1 workdir, $2 hostname
meta-data_creation() {
    local workdir=$1
    local hostname=$2
    cat <<EOF > "${workdir}/meta-data"
instance-id: ${hostname}
local-hostname: ${hostname}
EOF
echo "meta-data created"
}

#$1 workdir, $2 hostname, $3 id
user-data_creation() {
    local workdir=$1
    local hostname=$2
    local id=$3
    username="admin_${id}"
    plain_pass="Azerty-123-${id}"
    hashed_pass=$(openssl passwd -6 "$plain_pass")
    cat <<EOF > "${workdir}/user-data"
#cloud-config
hostname: ${hostname}
manage_etc_hosts: true
locale: en_GB.UTF-8
timezone: Europe/Brussels
keyboard:
  layout: be
  variant: ""
users:
  - name: ${username}
    groups: sudo
    shell: /bin/bash
    lock_passwd: false
    passwd: "${hashed_pass}"
    sudo: ALL=(ALL) ALL
ssh_pwauth: true
runcmd:
  - systemctl enable --now qemu-guest-agent
EOF
echo "user-data created"
}

#$1 workdir, $2 id
network-config_creation() {
    local workdir=$1
    local id=$2
    ip_addr="172.30.9.${id}/16"
    gateway="172.30.255.254"
    dns="172.30.255.254"
    cat <<EOF > "${workdir}/network-config"
version: 2
ethernets:
  id0:
    match:
      driver: virtio_net
    dhcp4: false
    addresses:
      - ${ip_addr}
    routes:
      - to: default
        via: ${gateway}
    nameservers:
      addresses:
        - ${dns}
EOF
echo "network-config created"
}

#$1 id, $2 workdir
files_creation() {
    local id=$1
    local workdir=$2
    hostname="ubu-srv-${id}"
    mkdir -p "$workdir"
    meta-data_creation $workdir $hostname
    user-data_creation $workdir $hostname $id
    network-config_creation $workdir $id
    echo "${workdir} and files created"
}




if [ -z "$1" ] || ! [[ "$1" =~ ^[1-9][0-9]*$ ]]; then
    echo "Gebruik: $0 <aantal_vms>"
    exit 1
fi

vms=$1
vm=0
while [ "$vm" -lt "$vms" ]; do
    id=$((100 + vm))
    workdir="/tmp/cloudinit_${id}"
    files_creation $id $workdir
    genisoimage -quiet -output "/var/lib/vz/template/iso/cidata-${id}.iso" -volid cidata -joliet -rock "${workdir}/user-data" "${workdir}/meta-data" "${workdir}/network-config"
    echo "iso image created"
    qm create $id --name "UBU-SVR-${id}" --memory 2048 --cores 1 --cpu x86-64-v2-AES --net0 virtio,bridge=vmbr0 --vmstatestorage vm_storage
    qm set $id --scsihw virtio-scsi-single
    qm set $id --scsi0 local-virtmach:32
    qm set $id --ide2 local:iso/ubuntu-26.04.01-live-server-amd64.iso,media=cdrom
    qm set $id --ide3 local:iso/cidata-${id}.iso,media=cdrom
    qm set $id --boot order="scsi0;ide2"
    qm set $id --onboot 1
    qm start $id
    echo "vm created"
    rm -rf "$workdir"
    vm=$((vm + 1))
done

echo "all the vm's are installed"

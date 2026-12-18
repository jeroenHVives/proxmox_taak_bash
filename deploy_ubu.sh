#/bin/bash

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
    ip_addr="192.168.1.${id}/24"
    cat <<EOF > "${WORK_DIR}/user-data"
autoinstall:
    version: 1
    locale: en_GB.UTF-8
    timezone: Europe/Brussels
  keyboard:
    layout: be
    variant: ""
  network:
    version: 2
    ethernets:
      id0:
        match:
          driver: virtio_net
        dhcp4: false
        addresses:
          - ${ip_addr}
  identity:
    hostname: ${hostname}
    username: ${username}
    password: "${hashed_pass}"
  ssh:
    install-server: true
    allow-pw: true
  storage:
    layout:
      name: lvm
  packages:
    - qemu-guest-agent
    - bind9
    - apache2
    - samba
  late-commands:
    - curtin in-target --target=/target -- systemctl enable qemu-guest-agent
EOF
echo "user-data created"
}

#$1 id, $2 workdir
files_creation() {
    local id=$1
    local workdir=$2
    hostname="ubu-srv-${id}"
    mkdir -p "$workdir"
    meta-data_creation $workdir $hostname
    user-data_creation $workdir $hostname $id
    echo "${workdir} and files created"
}




vms=$1
vm=1
while [ "$vm" -le "$vms" ]; do
    id=$((200 + $vm))
    workdir="/tmp/autoinstall_${id}"
    files_creation $id $workdir
    genisoimage -quiet -output "/var/lib/vz/template/iso/cidata-${id}.iso" -volid cidata -joliet -rock "${workdir}/user-data" "${workdir}/meta-data"
    echo "iso image created"
    qm create $id --name "UBU-SVR-$vm" --memory 2048 -cores 1 --cpu x86-64-v2-AES --net0 virtio,bridge=vmbr0 --vmstatestorage vm_storage
    qm set $id --scsihw virtio-scsi-single
    qm set $id --scsi0 local-virtmach:32
    qm set $id --ide2 local:iso/ubuntu-26.04.01-live-server-amd64.iso,media=cdrom
    qm set $id --ide3 local:iso/cidata-${id}.iso,media=cdrom
    qm set $id --boot order="scsi0;ide2"
    qm set $id --onboot 1
    qm start $id
    echo "vm created"
    rm -rf "$workdir"
done

echo "all the vm's are installed"

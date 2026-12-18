#/bin/bash
vms= 4
vm=1
while [ "$vm" -le "$vms" ]; do
    id = 200 + $vm
    qm create $id --name "UBU-SVR-$vm" --memory 2048 -cores 1 --cpu x86-64-v2-AES --net0 virtio,bridge=vmbr0
    qm set $id --scsihw virtio-scsi-single
    qm set $id --scsi0 local-virtmach:32
    qm set $id --ide2 local:iso/ubuntu-26.04.01-live-server-amd64.iso,media=cdrom
    qm set $id --boot order=ide2
    qm set $id --onboot 1
    ubuntu server installeren
    50-cloud-init.yaml aanmaken en invullen (op server)
    hostname = ubu_server_{vm}
    apt install bind apache samba
done
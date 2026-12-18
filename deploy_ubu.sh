#/bin/bash
vms= aantal vms
for vm in vms
    vm aanmaken
    vm auto restart
    ubuntu server installeren
    50-cloud-init.yaml aanmaken en invullen (op server)
    hostname = ubu_server_{vm}
    apt install bind apache samba

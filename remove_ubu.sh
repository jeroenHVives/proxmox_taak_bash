#!/bin/bash

#$1 id
remove_vm() {
    local id=$1
    local iso="/var/lib/vz/template/iso/cidata-${id}.iso"

    if qm status "$id" >/dev/null 2>&1; then
        qm stop "$id" >/dev/null 2>&1
        qm destroy "$id" --purge
        echo "vm ${id} removed"
    else
        echo "vm ${id} does not exist"
    fi

    if [ -f "$iso" ]; then
        rm -f "$iso"
        echo "iso image removed"
    fi
}

if [ -z "$1" ] || ! [[ "$1" =~ ^[1-9][0-9]*$ ]]; then
    echo "Gebruik: $0 <aantal_vms>"
    exit 1
fi

vms=$1
vm=0
while [ "$vm" -lt "$vms" ]; do
    id=$((100 + vm))
    remove_vm "$id"
    vm=$((vm + 1))
done

echo "all the vm's are removed"

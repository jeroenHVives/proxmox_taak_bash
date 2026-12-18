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

found=0
for iso in /var/lib/vz/template/iso/cidata-*.iso; do
    [ -e "$iso" ] || continue
    found=1
    id=$(basename "$iso" .iso)
    id=${id#cidata-}
    remove_vm "$id"
done

if [ "$found" -eq 0 ]; then
    echo "no deployed vm's found"
else
    echo "all the vm's are removed"
fi

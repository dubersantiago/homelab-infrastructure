# cambia el id 9001 por el id que quieras usar para la plantilla

id=9001

cd /root
wget https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2

qm create $id --name debian13-cloud --memory 2048 --cores 2 \
  --net0 virtio,bridge=vmbr0 --scsihw virtio-scsi-pci
qm set $id --scsi0 local-lvm:0,import-from=/root/debian-13-genericcloud-amd64.qcow2
qm set $id --boot order=scsi0
qm template $id
# Longhorn

## Prerequistes
All nodes need these installed:
    - open-iscsi
    - nfs-utils

Load kernel modules
```
modprobe iscsi_tcp
modprobe dm_crypt
modprobe nfs
modprobe nf_conntrack
```

## Install
Open these ports on all nodes
```
firewall-cmd --permanent \
    --add-port=9500-9505/tcp \
    --add-port=8500-8504/tcp \
    --add-port=9808/tcp

firewall-cmd --reload
```
```
kubectl create namespace longhorn-system

kubectl label namespace longhorn-system \
    pod-security.kubernetes.io/enforce=privileged \
    pod-security.kubernetes.io/audit=privileged \
    pod-security.kubernetes.io/warn=privileged \
    --overwrite
```

```
helm install longhorn longhorn/longhorn --namespace longhorn-system --version 1.13.1 --wait --timeout 10m
```

## Uninstall
Set Longhorn's deletion confirmation flag
```
kubectl -n longhorn-system patch settings.longhorn.io/deleting-confirmation-flag \
  --type=merge \
  -p '{"value":"true"}'
```

```
helm uninstall longhorn -n longhorn-system --no-hooks
```

Delete leftover webhooks
```
kubectl delete validatingwebhookconfiguration longhorn-webhook-validator --ignore-not-found
kubectl delete mutatingwebhookconfiguration longhorn-webhook-mutator --ignore-not-found
```

Strip finalizers from the remaining Longhorn resources
```
for crd in $(kubectl get crd -o name | grep longhorn.io); do
  res=${crd#*/}
  for obj in $(kubectl -n longhorn-system get "$res" -o name); do
    kubectl -n longhorn-system patch "$obj" --type=merge -p '{"metadata":{"finalizers":null}}'
  done
done
```
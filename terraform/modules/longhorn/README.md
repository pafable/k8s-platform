# Longhorn

## Prerequistes
All nodes need these:
    - open-iscsi
    - nfs-utils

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
helm install longhorn longhorn/longhorn --namespace longhorn-system --version 1.13.1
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
kubectl  delete validatingwebhookconfiguration longhorn-webhook-validator
```

Strip finalizers from the remaining Longhorn resources
```
for crd in $(kubectl get crd -o name | grep longhorn.io); do
  for res in $(kubectl -n longhorn-system get "${crd#*/}" -o name 2>/dev/null); do
    kubectl -n longhorn-system patch "$res" --type=merge -p '{"metadata":{"finalizers":null}}'
  done
done
```
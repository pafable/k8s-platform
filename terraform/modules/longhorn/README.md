# Longhorn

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
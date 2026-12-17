# Longhorn

## Install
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
```
helm uninstall longhorn -n longhorn-system --no-hooks
```
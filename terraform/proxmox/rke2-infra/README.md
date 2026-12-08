# RKE2 Infrastructure

[RKE2](https://docs.rke2.io/)

File location:

- kubectl - `/var/lib/rancher/rke2/bin/kubectl`
- rke2-killall.sh & rke2-uninstall.sh - `/usr/bin`
- kubeconfig - `/etc/rancher/rke2/rke2.yaml`
- token - `/var/lib/rancher/rke2/server/node-token`

## Procedures
1. Open ports:
    
    | Port        | Protocol | Node          | Description            | 
    | ----------- | -------- | ------------- | ---------------------- |
    | 6443        | TCP      | Control Plane     | Kubernetes API server  |
    | 9345        | TCP      | Control Plane   | RKE2 supervisor API    |
    | 10250       | TCP      | All Nodes     | Kubelet metrics        |
    | 2379        | TCP      | Control Plane | etcd client port       |
    | 2380        | TCP      | Control Plane | etcd peer port         |
    | 2381        | TCP      | Control Plane | etcd metrics port      |
    | 30000-32767 | TCP      | All Nodes     | NodePort port range    |

## First Control Plane Node Installation
1. Open ports
```
firewall-cmd --permanent \
    --add-port=6443/tcp \
    --add-port=9345/tcp \
    --add-port=10250/tcp \
    --add-port=2379-2381/tcp \
    --add-port=30000-32767/tcp

firewall-cmd --reload && firewall-cmd --list-all
```

Add the following to the firewall to allow pods and services to communicate with each other. This is required for RKE2 to work properly with firewalld.
```
firewall-cmd --permanent --add-port=6443/tcp #apiserver
firewall-cmd --permanent --zone=trusted --add-source=10.42.0.0/16 #pods
firewall-cmd --permanent --zone=trusted --add-source=10.43.0.0/16 #services
firewall-cmd --reload
```

Before proceeding to step #2 make sure to configure kube-vip config.yaml in Install kube-vip's step 2.

Create directory for RKE2 config:
```angular2html
mkdir -p /etc/rancher/rke2
```

Create audit policy file at `/etc/rancher/rke2/audit-policy.yaml` with the following content:
```
apiVersion: audit.k8s.io/v1
kind: Policy
metadata:
  name: rke2-audit-policy
rules:
  - level: Metadata
    resources:
      - group: ""
        resources: ["secrets"]
  - level: RequestResponse
    resources:
      - group: ""
        resources: ["*"]
```

2. Install RKE2
```
curl -sfL http://street.home.pafable.com/install_rke2.sh | INSTALL_RKE2_TYPE=server sh -
```

3. Copy rke2-cis-sysctl.conf
You need it because protect-kernel-defaults: true, which the CIS profile turns on and the STIG requires, changes how the kubelet treats kernel settings.
```
cp -f /usr/share/rke2/rke2-cis-sysctl.conf /etc/sysctl.d/60-rke2-cis.conf
```

Restart systemd-sysctl to apply the new sysctl settings:
```
systemctl restart systemd-sysctl
```

4. Create ETCD USER
```
useradd -r -c "etcd user" -s /sbin/nologin -M etcd -U
chown -R etcd:etcd /var/lib/rancher/rke2/server/db/etcd
```
```
systemctl enable --now rke2-server.service \
    && systemctl status rke2-server.service
```

4. Config.yaml
The config.yaml file is located at `/etc/rancher/rke2/config.yaml`. Should look like this on the first control plane node:
```
profile: "cis"
selinux: true
secrets-encryption: true
secrets-encryption-provider: aescbc
token: YOUR_CLUSTER_TOKEN
write-kubeconfig-mode: "0600"

tls-san:
  - <IP_ADDRESS_OF_VIP>
  - k8s.example.local

kube-apiserver-arg:
  - "tls-min-version=[VersionTLS12]"
  - "tls-cipher-suites=[TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384]"
kube-controller-manager-arg:
  - "tls-min-version=[VersionTLS12]"
  - "tls-cipher-suites=[TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384]"
kube-scheduler-arg:
  - "tls-min-version=[VersionTLS12]"
  - "tls-cipher-suites=[TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384]"
kubelet-arg:
  - "tls-min-version=[VersionTLS12]"
  - "tls-cipher-suites=[TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384]"
etcd-arg:
  - "cipher-suites=[TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384]"

```

## Adding Additional Control Plane Nodes
1. Open ports by following the same procedure as in Control Plane Node Installation step #1

2. Create RKE2 config.yaml file
```
mkdir -p /etc/rancher/rke2/
```
```
vim /etc/rancher/rke2/config.yaml
```
config.yaml should look like this:
```
profile: "cis"
protect-kernel-defaults: true
selinux: true
server: https://rke2-cluster-01.home.pafable.com:9345
secrets-encryption: true
secrets-encryption-provider: aescbc
token: <control-plane-token>
write-kubeconfig-mode: "0600"

tls-san:
  - <IP_ADDRESS_OF_VIP>
  - rke2-cluster-01.home.pafable.com

kube-apiserver-arg:
  - "tls-min-version=VersionTLS12"
  - "tls-cipher-suites=TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384"
  - "anonymous-auth=false"
  - "authorization-mode=RBAC,Node"
  - "audit-log-mode=blocking-strict"
  - "audit-log-maxage=30"
  - "audit-policy-file=/etc/rancher/rke2/audit-policy.yaml"

kube-controller-manager-arg:
  - "tls-min-version=VersionTLS12"
  - "tls-cipher-suites=TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384"
  - "use-service-account-credentials=true"
  - "bind-address=127.0.0.1"

kube-scheduler-arg:
  - "tls-min-version=VersionTLS12"
  - "tls-cipher-suites=TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384"

kubelet-arg:
  - "anonymous-auth=false"
  - "authorization-mode=Webhook"
  - "read-only-port=0"
  - "streaming-connection-idle-timeout=5m"

etcd-arg:
  - "cipher-suites=[TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384]"
```

3. Install RKE2 Server
```
curl -sfL http://street.home.pafable.com/install_rke2.sh | INSTALL_RKE2_TYPE=server sh -
```

4. Copy rke2-cis-sysctl.conf
You need it because protect-kernel-defaults: true, which the CIS profile turns on and the STIG requires, changes how the kubelet treats kernel settings.
```
cp -f /usr/share/rke2/rke2-cis-sysctl.conf /etc/sysctl.d/60-rke2-cis.conf
```

Restart systemd-sysctl to apply the new sysctl settings:
```
systemctl restart systemd-sysctl
```

5. Create ETCD USER
```
useradd -r -c "etcd user" -s /sbin/nologin -M etcd -U
chown -R etcd:etcd /var/lib/rancher/rke2/server/db/etcd
```

6. Enable and start RKE2 server
```
systemctl enable --now rke2-server.service 
systemctl status rke2-server.service
```

## Install kube-vip
Kube-Vip docs: [https://kube-vip.io/docs/](https://kube-vip.io/docs/)
1. Save an unused IP address for the virtual IP (VIP) of the control plane node

2. Configure RKE2 with VIP
```
mkdir -p /etc/rancher/rke2/
```
```
vim /etc/rancher/rke2/config.yaml
```
Put these in the file:
```
token: YOUR_CLUSTER_TOKEN

tls-san:
  - <IP_ADDRESS_OF_VIP>
  - k8s.example.local
```

3. Install kube-vip RBAC
```
mkdir -p /var/lib/rancher/rke2/server/manifests/

curl -s \
  https://kube-vip.io/manifests/rbac.yaml \
  -o /var/lib/rancher/rke2/server/manifests/kube-vip-rbac.yaml
```

4. Generate DaemonSet manifest for kube-vip
```
export VIP=<IP_ADDRESS_OF_VIP>
export INTERFACE=ens18
export KVVERSION=vX.Y.Z

export CTR=/var/lib/rancher/rke2/bin/ctr
export CONTAINERD_SOCK=/run/k3s/containerd/containerd.sock
```
```
$CTR \
  --address $CONTAINERD_SOCK \
  --namespace k8s.io \
  image pull ghcr.io/kube-vip/kube-vip:$KVVERSION
```

```
$CTR \
  --address $CONTAINERD_SOCK \
  --namespace k8s.io \
  run --rm --net-host \
  ghcr.io/kube-vip/kube-vip:$KVVERSION \
  vip /kube-vip manifest daemonset \
  --interface $INTERFACE \
  --address $VIP \
  --inCluster \
  --taint \
  --controlplane \
  --arp \
  --leaderElection \
  | sudo tee /var/lib/rancher/rke2/server/manifests/kube-vip.yaml
```

5. Verify kube-vip Install
```
kubectl get daemonset -n kube-system
kubectl get pods -n kube-system -o wide | grep kube-vip
kubectl logs -n kube-system \
  -l name=kube-vip-ds \
  --tail=100
```

You should see the IP of your VIP assigned to your interface
```
ip addr show ens18
```

## Worker Node Installation
1. Open ports
```
firewall-cmd --permanent \
    --add-port=10250/tcp \
    --add-port=30000-32767/tcp

firewall-cmd --permanent --zone=trusted --add-source=10.42.0.0/16 #pods
firewall-cmd --permanent --zone=trusted --add-source=10.43.0.0/16 #services
    
firewall-cmd --reload && firewall-cmd --list-all
```

2. Added control plane token
```
mkdir -p /etc/rancher/rke2/
```
```
vim /etc/rancher/rke2/config.yaml
```
config.yaml should look like this:
```
profile: "cis"
selinux: true
server: https://rke2-cluster-01.home.pafable.com:9345
token: <cluster token>

kubelet-arg:
  - "anonymous-auth=false"
  - "authorization-mode=Webhook"
  - "read-only-port=0"
  - "streaming-connection-idle-timeout=5m"
```

3. Install RKE2 Agent
```
curl -sfL https://get.rke2.io | INSTALL_RKE2_TYPE="agent" sh -
```

4. Fix CIS profile issues with kubelet
You need it because protect-kernel-defaults: true, which the CIS profile turns on and the STIG requires, changes how the kubelet treats kernel settings.
```
cp -f /usr/share/rke2/rke2-cis-sysctl.conf /etc/sysctl.d/60-rke2-cis.conf
```

Restart systemd-sysctl to apply the new sysctl settings:
```
systemctl restart systemd-sysctl
```

5. Enable and start RKE2 agent
```
systemctl enable --now rke2-agent.service \
    && systemctl status rke2-agent.service
```
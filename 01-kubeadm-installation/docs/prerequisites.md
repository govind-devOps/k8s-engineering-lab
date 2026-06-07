# Prerequisites

## Infrastructure

### Control Plane

Recommended:

* 2 vCPU
* 4 GB RAM
* 40 GB Disk

### Worker Node

Recommended:

* 2 vCPU
* 4 GB RAM
* 40 GB Disk

## AWS Security Group

### Control Plane

Allow:

| Port      | Purpose               |
| --------- | --------------------- |
| 6443      | Kubernetes API Server |
| 2379-2380 | etcd                  |
| 10250     | kubelet               |
| 10257     | controller manager    |
| 10259     | scheduler             |

### Worker Nodes

Allow:

| Port        | Purpose           |
| ----------- | ----------------- |
| 10250       | kubelet           |
| 30000-32767 | NodePort Services |

## DNS

Nodes must resolve:

* github.com
* registry.k8s.io
* quay.io

## Time Synchronization

Ensure chronyd is running.

```bash
systemctl status chronyd
```

## Required Access

* Root access
* Internet access
* AWS Security Group permissions


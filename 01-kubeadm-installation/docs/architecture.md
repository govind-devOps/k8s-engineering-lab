# Cluster Architecture

## Topology

```text
                     +------------------+
                     | Control Plane    |
                     | kube-apiserver   |
                     | etcd             |
                     | scheduler        |
                     | controller-mgr   |
                     +--------+---------+
                              |
                              |
          ---------------------------------------
          |                                     |
          |                                     |
+---------+---------+              +------------+---------+
| Worker Node 1     |              | Worker Node 2        |
| kubelet           |              | kubelet              |
| containerd        |              | containerd           |
| Cilium            |              | Cilium               |
+-------------------+              +----------------------+
```

## Components

### kube-apiserver

Central management endpoint for Kubernetes.

### etcd

Distributed key-value datastore used by Kubernetes.

### kube-scheduler

Schedules pods onto nodes.

### kube-controller-manager

Runs control loops responsible for cluster state.

### kubelet

Node agent responsible for managing pods.

### containerd

Container runtime implementing CRI.

### Cilium

eBPF-powered networking and security platform.

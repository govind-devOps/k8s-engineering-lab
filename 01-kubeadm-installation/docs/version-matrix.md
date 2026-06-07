# Version Matrix

This repository intentionally pins versions to ensure reproducibility.

| Component  | Version           |
| ---------- | ----------------- |
| OS         | Amazon Linux 2023 |
| Kubernetes | 1.34.x            |
| kubeadm    | 1.34.x            |
| kubelet    | 1.34.x            |
| kubectl    | 1.34.x            |
| containerd | 2.x               |
| CNI        | Cilium            |

## Versioning Policy

* Avoid using "latest" in production environments.
* Upgrade Kubernetes one minor version at a time.
* Keep kubelet and kubeadm versions aligned.
* Maintain worker nodes at the same version as the control plane.

## Compatibility Rules

* kubeadm version >= kubelet version
* Control plane version >= worker node version
* Container runtime must support CRI

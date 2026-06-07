#!/usr/bin/env bash

set -euo pipefail

#################################################

# Kubernetes Preflight Validation

#

# OS          : Amazon Linux 2023

# Kubernetes  : 1.34.x

# Runtime     : containerd

#

# Purpose:

# Validate whether a node is ready for

# Kubernetes bootstrap.

#################################################

PASSES=()
CRITICAL_FAILURES=()
REMEDIATIONS=()
EXPECTED_MISSING=()

REPORT_FILE="/tmp/k8s-preflight-report.txt"

pass() {
PASSES+=("$1")
}

critical() {
CRITICAL_FAILURES+=("$1")
}

remediation() {
REMEDIATIONS+=("$1")
}

expected() {
EXPECTED_MISSING+=("$1")
}

#############################################

# Root Validation

#############################################

if [[ $EUID -eq 0 ]]; then
pass "Running as root"
else
critical "Must run as root"
fi

#############################################

# OS Validation

#############################################

if grep -q "Amazon Linux" /etc/os-release; then
pass "Amazon Linux detected"
else
critical "Unsupported operating system"
fi

#############################################

# Hostname Validation

#############################################

HOSTNAME_VALUE=$(hostname)

case "$HOSTNAME_VALUE" in
localhost|localhost.localdomain)
remediation "Hostname is set to ${HOSTNAME_VALUE}"
;;
*)
pass "Hostname configured as ${HOSTNAME_VALUE}"
;;
esac

#############################################

# CPU Validation

#############################################

CPU_COUNT=$(nproc)

if [[ "$CPU_COUNT" -ge 2 ]]; then
pass "CPU count = ${CPU_COUNT}"
else
critical "Minimum 2 CPUs required (found ${CPU_COUNT})"
fi

#############################################

# Memory Validation

#############################################

MEM_MB=$(free -m | awk '/Mem:/ {print $2}')

if [[ "$MEM_MB" -ge 3800 ]]; then
pass "Memory = ${MEM_MB}MB"
else
critical "Minimum 4GB RAM required (found ${MEM_MB}MB)"
fi

#############################################

# Disk Validation

#############################################

FREE_GB=$(df -BG / | awk 'NR==2 {gsub("G","",$4); print $4}')

if [[ "$FREE_GB" -ge 18 ]]; then
pass "Disk available = ${FREE_GB}GB"
else
critical "Minimum 18GB free disk required (found ${FREE_GB}GB)"
fi

#############################################

# Internet Connectivity Validation

#############################################

for SITE in registry.k8s.io github.com quay.io; do
if timeout 5 bash -c "</dev/tcp/${SITE}/443" >/dev/null 2>&1; then
pass "Connectivity to ${SITE}"
else
critical "Cannot reach ${SITE}"
fi
done

#############################################

# DNS Validation

#############################################

for HOST in registry.k8s.io github.com quay.io; do
if getent hosts "${HOST}" >/dev/null 2>&1; then
pass "DNS resolves ${HOST}"
else
critical "DNS resolution failed for ${HOST}"
fi
done

#############################################

# Time Synchronization Validation

#############################################

if systemctl is-active --quiet chronyd; then
pass "chronyd service active"
else
critical "chronyd service not running"
fi

#############################################

# Swap Validation

#############################################

if swapon --show | grep -q .; then
remediation "Swap is enabled"
else
pass "Swap disabled"
fi

#############################################

# Kernel Module Validation

#############################################

for MODULE in overlay br_netfilter; do
if lsmod | grep -q "^${MODULE}"; then
pass "${MODULE} kernel module loaded"
else
remediation "${MODULE} kernel module not loaded"
fi
done

#############################################

# Sysctl Validation

#############################################

if lsmod | grep -q "^br_netfilter"; then

```
IPTABLES=$(sysctl -n net.bridge.bridge-nf-call-iptables)

if [[ "$IPTABLES" == "1" ]]; then
    pass "net.bridge.bridge-nf-call-iptables=1"
else
    remediation "net.bridge.bridge-nf-call-iptables is not configured"
fi

IP6TABLES=$(sysctl -n net.bridge.bridge-nf-call-ip6tables)

if [[ "$IP6TABLES" == "1" ]]; then
    pass "net.bridge.bridge-nf-call-ip6tables=1"
else
    remediation "net.bridge.bridge-nf-call-ip6tables is not configured"
fi
```

fi

IP_FORWARD=$(sysctl -n net.ipv4.ip_forward)

if [[ "$IP_FORWARD" == "1" ]]; then
pass "net.ipv4.ip_forward=1"
else
remediation "net.ipv4.ip_forward is not configured"
fi

#############################################

# Container Runtime Validation

#############################################

if command -v containerd >/dev/null 2>&1; then
pass "containerd installed"
else
expected "containerd not installed (expected on fresh VM)"
fi

#############################################

# CRICTL Validation

#############################################

if command -v crictl >/dev/null 2>&1; then
pass "crictl installed"
else
expected "crictl not installed (expected on fresh VM)"
fi

#############################################

# Kubernetes Binary Validation

#############################################

for BIN in kubeadm kubelet kubectl; do

```
if command -v "$BIN" >/dev/null 2>&1; then
    pass "${BIN} installed"
else
    expected "${BIN} not installed (expected on fresh VM)"
fi
```

done

#############################################

# Port Validation

#############################################

for PORT in 6443 2379 2380 10250 10257 10259; do

```
if ss -tulnp | grep -q ":${PORT} "; then
    remediation "Port ${PORT} already in use"
else
    pass "Port ${PORT} available"
fi
```

done

#############################################

# Generate Report

#############################################

{
echo
echo "================================================="
echo "PASSED CHECKS"
echo "================================================="

if [[ ${#PASSES[@]} -eq 0 ]]; then
echo "None"
else
for item in "${PASSES[@]}"; do
echo "✓ ${item}"
done
fi

echo
echo "================================================="
echo "CRITICAL FAILURES"
echo "================================================="

if [[ ${#CRITICAL_FAILURES[@]} -eq 0 ]]; then
echo "None"
else
for item in "${CRITICAL_FAILURES[@]}"; do
echo "✗ ${item}"
done
fi

echo
echo "================================================="
echo "REMEDIATION REQUIRED"
echo "================================================="

if [[ ${#REMEDIATIONS[@]} -eq 0 ]]; then
echo "None"
else
for item in "${REMEDIATIONS[@]}"; do
echo "- ${item}"
done
fi

echo
echo "================================================="
echo "EXPECTED MISSING COMPONENTS"
echo "================================================="

if [[ ${#EXPECTED_MISSING[@]} -eq 0 ]]; then
echo "None"
else
for item in "${EXPECTED_MISSING[@]}"; do
echo "- ${item}"
done
fi

echo
echo "================================================="
echo "BOOTSTRAP READINESS SUMMARY"
echo "================================================="

echo "Passed Checks               : ${#PASSES[@]}"
echo "Critical Failures           : ${#CRITICAL_FAILURES[@]}"
echo "Remediation Required        : ${#REMEDIATIONS[@]}"
echo "Expected Missing Components : ${#EXPECTED_MISSING[@]}"

echo
echo "================================================="
echo "FINAL STATUS"
echo "================================================="

if [[ ${#CRITICAL_FAILURES[@]} -eq 0 ]]; then
echo "READY TO RUN BOOTSTRAP SCRIPT: YES"
echo
echo "Reason:"
echo "No critical blockers detected."
echo "Bootstrap script will remediate remaining configuration requirements."
else
echo "READY TO RUN BOOTSTRAP SCRIPT: NO"
echo
echo "Reason:"
echo "Critical blockers detected."
echo "Resolve critical failures before running bootstrap scripts."
fi

} | tee "${REPORT_FILE}"

echo
echo "Report written to: ${REPORT_FILE}"

if [[ ${#CRITICAL_FAILURES[@]} -eq 0 ]]; then
exit 0
else
exit 1
fi

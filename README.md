# Flying Nimbus

Flying Nimbus is a CSUMB CS Online capstone project that provisions a small
Kubernetes environment on local Proxmox. OpenTofu creates the Ubuntu virtual
machines, Ansible configures them and bootstraps Kubernetes, and Kubernetes
hosts the Docker Example Voting App.

## System overview

The environment is managed from `P-FN-LOOKOUT`, an Ubuntu jumpbox at
`192.168.100.10`. The jumpbox runs OpenTofu, Ansible, kubectl, Helm, Bind9,
and chrony.

The Proxmox hosts are `P-FN-ONESTAR` at `192.168.255.2` and
`P-FN-TWOSTAR` at `192.168.255.3`. The Kubernetes VMs use VLAN 420 and the
`10.1.1.0/24` network:

| VM | Role | Address |
|---|---|---|
| `v-fn-controlplane` | Kubernetes control plane | `10.1.1.1` |
| `v-fn-worker1` | Kubernetes worker | `10.1.1.2` |
| `v-fn-worker2` | Kubernetes worker | `10.1.1.3` |

Calico provides pod networking, MetalLB provides the application VIP
`10.1.1.10`, and Traefik routes web requests by hostname. The voting app is
available at:

```text
http://vote.nimbus.discotechnology.net
http://result.nimbus.discotechnology.net
```

## Repository structure

```text
flying-nimbus/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── terraform.tfvars.example
├── ansible/
│   ├── ansible.cfg
│   ├── inventory/
│   │   └── 00-hosts.yaml
│   ├── files/
│   │   ├── 50-metallb-config.yaml
│   │   ├── 60-traefik-values.yaml
│   │   └── 70-voting-app.yaml
│   └── playbooks/
│       ├── 00-deploy-nimbus.yaml
│       ├── 10-connectivity.yaml
│       ├── 20-baseline.yaml
│       ├── 30-cluster-bootstrap.yaml
│       ├── 40-admin-tools.yaml
│       ├── 50-install-metallb.yaml
│       ├── 60-install-traefik.yaml
│       └── 70-deploy-voting-app.yaml
└── dns/
    └── nimbus.discotechnology.net.zone
```

The OpenTofu files define the Proxmox provider, VM resources, variables, and
outputs. The Ansible inventory identifies the Kubernetes nodes. The numbered
playbooks run in order, and the files directory contains the manifests and
Helm values used by the later playbooks.

## Building the environment

The build runs from `P-FN-LOOKOUT`.

### 1. Prepare the SSH key and Proxmox template

The VM user receives the public key generated on the jumpbox:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/flying-nimbus
```

The Proxmox host must contain the Ubuntu cloud-init template used by the VM
definitions. The current template VM ID is `9000`.

### 2. Configure OpenTofu

From the repository root, create the local variables file and add the Proxmox
API token:

```bash
cp terraform.tfvars.example terraform.tfvars
```

The token is sensitive and must not be committed.

### 3. Provision the virtual machines

Initialize, validate, review, and apply the OpenTofu configuration:

```bash
tofu init
tofu fmt -check
tofu validate
tofu plan
tofu apply
```

OpenTofu creates the control plane and two worker VMs with their static
addresses on VLAN 420.

### 4. Run the Ansible workflow

Change to the Ansible directory, check the master playbook syntax, and run the
complete playbook:

```bash
cd ansible
ansible-playbook --syntax-check playbooks/00-deploy-nimbus.yaml
ansible-playbook --ask-become-pass playbooks/00-deploy-nimbus.yaml
```

The master playbook runs the connectivity check, operating-system baseline,
Kubernetes bootstrap, administration-tool installation, MetalLB installation,
Traefik installation, and voting-app deployment in order.

### 5. Verify the deployment

The completed environment can be checked from the jumpbox:

```bash
kubectl get nodes
kubectl get pods --all-namespaces
kubectl get services,gateway,httproute --namespace voting
curl http://vote.nimbus.discotechnology.net
curl http://result.nimbus.discotechnology.net
```

## Tearing down the environment

From the repository root, OpenTofu can remove the provisioned VMs:

```bash
tofu destroy
```

The Proxmox template and the project source files remain available for a later
rebuild.

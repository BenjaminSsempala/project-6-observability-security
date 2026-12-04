# Ansible

`site.yml` configures the EC2 host in the `app` inventory group with two roles:

| Role | Does |
|---|---|
| `docker` | Installs Docker and enables it at boot |
| `monitoring` | Copies the Prometheus config and Grafana provisioning files to `/opt/monitoring`, then runs Node Exporter, Prometheus and Grafana as containers |

The monitoring containers use host networking and listen on `127.0.0.1` only (Node Exporter 9100, Prometheus 9090, Grafana 3001), so they are reachable from the host and through an SSH tunnel, not from the internet. Prometheus and Grafana keep their data in the `prometheus-data` and `grafana-data` Docker volumes, and all three restart automatically (`unless-stopped`). When a configuration file changes, the role restarts the container that uses it.

The role reads the Grafana dashboard, dashboard provider and alert rule from `../grafana/`, so the files in the repository are the ones deployed. The app container itself is deployed by Jenkins, not Ansible.

## Inventory and SSH

The inventory connects as `ec2-user` over SSH. `inventory/hosts.example.yml` is a shareable template; copy it to `inventory/hosts.yml` (ignored by Git) and set the instance's public IP and the private-key path. The private key in `.ssh/` is also ignored. Never commit either.

The instance security group must allow port 22 from the controller's public IP, and the controller must trust the instance's SSH host key. Keep host-key checking enabled and verify a new host key through a trusted channel (for example Systems Manager) before connecting.

## Controller dependencies

From this directory, install the project-local Ansible environment:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/ansible-galaxy collection install -r requirements.yml -p ./collections
```

The virtual environment and downloaded collections are ignored by Git. `ansible.cfg` tells Ansible where to find the project's collections; the `community.docker` collection provides the `docker_container` module.

## Running

```bash
.venv/bin/ansible -i inventory/hosts.yml app -m ansible.builtin.ping
.venv/bin/ansible-playbook -i inventory/hosts.yml site.yml --check --diff
.venv/bin/ansible-playbook -i inventory/hosts.yml site.yml
```

A second run should report `changed=0`.

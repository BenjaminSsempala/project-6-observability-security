# Ansible

`site.yml` runs the Docker role against the `app` inventory group. The inventory uses SSH to connect as `ec2-user` to the EC2 host. `inventory/hosts.example.yml` is a shareable template; the local `inventory/hosts.yml` is ignored by Git.

Before running a playbook, set the instance's public IP and the path to the controller's private key in the local inventory. The matching public key must be authorized on EC2, the instance security group must allow port 22 from the controller's public IP, and the controller must verify and trust the instance's SSH host key. Never commit the private key.

## Controller dependencies

From this directory, install the project-local Ansible environment:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/ansible-galaxy collection install -r requirements.yml -p ./collections
```

The virtual environment and downloaded collections are ignored by Git. `ansible.cfg` tells Ansible where to find the project's collections. Ansible connects to the host over SSH.

## Connection status

The inventory's private-key path is a placeholder. An SSH key has not yet been configured on the current EC2 host, and the Terraform SSH access rules have not yet been applied. Keep SSH host-key checking enabled and verify the host key through a trusted channel before connecting.

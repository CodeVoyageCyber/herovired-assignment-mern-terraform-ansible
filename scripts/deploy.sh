#!/usr/bin/env bash
set -euo pipefail

: "${MONGO_ROOT_PASSWORD:?Set MONGO_ROOT_PASSWORD in the environment before deploying}"
: "${MONGO_APP_PASSWORD:?Set MONGO_APP_PASSWORD in the environment before deploying}"

cd "$(dirname "$0")/../terraform"

echo "[1/4] Initializing Terraform..."
terraform init

echo "[2/4] Reviewing Terraform plan..."
terraform plan

echo "[3/4] Applying Terraform infrastructure..."
terraform apply -auto-approve

WEB_IP=$(terraform output -raw web_public_ip)
DB_IP=$(terraform output -raw db_private_ip)
KEY_PATH="$(terraform output -raw ssh_private_key_path)"

cat > ../ansible/inventory/hosts.ini <<EOF
[webservers]
web1 ansible_host=${WEB_IP} ansible_user=ubuntu ansible_ssh_private_key_file=${KEY_PATH}

[databases]
db1 ansible_host=${DB_IP} ansible_user=ubuntu ansible_ssh_private_key_file=${KEY_PATH}
db1 ansible_ssh_common_args='-o ProxyCommand="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -i ${KEY_PATH} -W %h:%p ubuntu@${WEB_IP}"'

[all:vars]
ansible_python_interpreter=/usr/bin/python3
ansible_connection=ssh
EOF

cp ../ansible/group_vars/all.yml ../ansible/group_vars/all.yml.bak 2>/dev/null || true

cat > ../ansible/group_vars/all.yml <<EOF
---
app_repo_url: "https://github.com/UnpredictablePrashant/TravelMemory.git"
app_path: "/opt/travelmemory"
backend_port: 3001
frontend_port: 3000
frontend_host: "0.0.0.0"
web_public_ip: "${WEB_IP}"

db_private_ip: "${DB_IP}"
mongo_db_name: "travelmemory"
mongo_root_user: "adminuser"
mongo_root_password: '{{ lookup("env", "MONGO_ROOT_PASSWORD") }}'
mongo_app_user: "travelmemoryapp"
mongo_app_password: '{{ lookup("env", "MONGO_APP_PASSWORD") }}'

backend_env:
  PORT: "{{ backend_port }}"
  MONGO_URI: "mongodb://{{ mongo_app_user }}:{{ mongo_app_password }}@{{ db_private_ip }}:27017/{{ mongo_db_name }}?authSource={{ mongo_db_name }}"

frontend_env:
  REACT_APP_BACKEND_URL: "http://{{ web_public_ip }}:{{ backend_port }}"
EOF

echo "[4/4] Running Ansible deployment..."
ansible-playbook ../ansible/site.yml -i ../ansible/inventory/hosts.ini

echo "Deployment complete."
echo "Frontend URL: http://${WEB_IP}:3000"
echo "Backend URL: http://${WEB_IP}:3001/hello"

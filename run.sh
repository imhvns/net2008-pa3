#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

mkdir -p evidence

if [[ "${1:-}" == "destroy" ]]; then
    terraform -chdir=infra init
    terraform -chdir=infra destroy -auto-approve
    exit 0
fi

if [[ $# -gt 0 ]]; then
    echo "Usage: ./run.sh [destroy]"
    exit 1
fi

echo "=== Building Docker image ==="
docker build -t net2008-pa3:1.0 ./app

echo "=== Initializing Terraform ==="
terraform -chdir=infra init

echo "=== Applying Terraform ==="
terraform -chdir=infra apply -auto-approve 2>&1 | tee evidence/terraform_apply.txt

echo "=== Reading Terraform outputs ==="
export STUDENT_ID_LAST4="$(terraform -chdir=infra output -raw student_id_last4)"
REPORT_URL="$(terraform -chdir=infra output -raw report_url)"

echo "=== Running Ansible (first run) ==="
ansible-playbook -i ansible/inventory.ini ansible/site.yml

echo "=== Running Ansible (second run) ==="
ansible-playbook -i ansible/inventory.ini ansible/site.yml 2>&1 | tee evidence/ansible_run2.txt

echo "=== Validating reports ==="
python3 tools/check_report.py "$REPORT_URL" 2>&1 | tee evidence/check_report.txt

echo "=== Saving published JSON summary ==="
curl --fail --silent --show-error \
    "$REPORT_URL/summary.json" \
    -o evidence/summary.json

echo "=== Pipeline completed successfully ==="
echo "Report available at: $REPORT_URL"

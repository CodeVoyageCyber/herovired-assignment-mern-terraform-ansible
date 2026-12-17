# TravelMemory deployment with Terraform and Ansible

This repository contains an in-progress implementation of the assignment to deploy [TravelMemory](https://github.com/UnpredictablePrashant/TravelMemory), a MERN application, on AWS. Terraform defines the network and EC2 infrastructure, and Ansible configures MongoDB and the application hosts.

## Assignment completion status

**The assignment is not complete yet.** Infrastructure and deployment code are present, but there are configuration mismatches that need fixing before the Terraform and Ansible workflow can be relied on. The repository also does not contain evidence of a successful end-to-end deployment, a completed implementation report, screenshots/video, or the separate file containing the repository link for Vlearn.

| Assignment part | Current implementation | Status |
| --- | --- | --- |
| AWS and Terraform setup | AWS provider and Terraform project are defined. The provider region variable is currently missing. | Incomplete |
| VPC and networking | VPC, public/private subnets, internet gateway, NAT gateway, and route tables are defined. | Code present; not validated/deployed |
| EC2 instances | Public web and private database instances are defined. | Code present; not validated/deployed |
| Security groups and IAM | Web/database security groups exist. No EC2 IAM role or instance profile is defined. | Incomplete |
| Terraform output | Web public IP and private IP outputs are declared. | Present; deployment script references mismatched output names too |
| Ansible and Node.js | Inventory, playbook, Node.js role, and app role are present. | Partially implemented; configuration needs correction |
| MongoDB | Install, bind address, and user creation tasks are present. MongoDB authorization is not enabled in its config. | Incomplete security setup |
| Application deployment | Repository clone, dependency installation, frontend build, and PM2 start tasks are present. | Not demonstrated end to end |
| Security hardening | Some network access is restricted in security groups. Host firewall and SSH root-login hardening are absent. | Incomplete |
| Report and demo | This README describes the project and its current state. No deployment screenshots/video or completed implementation report are included. | Missing |
| Vlearn submission file | No separate text, Word, or PDF file with the GitHub repository URL is present. | Missing |

## What has been implemented

Terraform describes a VPC with one public and one private subnet. The public subnet has an internet gateway route and hosts the web EC2 instance. The private subnet routes outbound traffic through a NAT gateway and hosts the database EC2 instance without a public IP. Security groups restrict web SSH to a configurable administrator address and MongoDB/DB SSH to traffic originating from the web security group.

Ansible has a MongoDB role and web-host roles. The database role installs MongoDB and attempts to create an administrative user and an application database user. The web roles install Node.js, clone TravelMemory, install backend and frontend dependencies, build the frontend, and start the backend and frontend through PM2.

The intended component flow is:

```text
Browser -> React frontend on the web EC2 -> Express backend on the web EC2 -> MongoDB on the private EC2
```

This is the intended design in the code; it has not yet been verified with a successful deployment.

## Repository map

### Terraform infrastructure

- [Provider and required versions](terraform/providers.tf)
- [Terraform variables](terraform/variables.tf)
- [VPC, subnets, gateways, and routes](terraform/vpc.tf)
- [EC2 instances and SSH key pair](terraform/ec2.tf)
- [Security groups](terraform/security-groups.tf)
- [Shared AMI and SSH key resources](terraform/shared.tf)
- [Terraform outputs](terraform/outputs.tf)
- [Example variable values](terraform/terraform.tfvars.example)

### Ansible configuration

- [Main playbook](ansible/site.yml)
- [Ansible configuration](ansible/ansible.cfg)
- [Host inventory](ansible/inventory/hosts.ini)
- [Shared application and database variables](ansible/group_vars/all.yml)
- [Node.js installation role](ansible/roles/nodejs/tasks/main.yml)
- [Application deployment role](ansible/roles/app/tasks/main.yml)
- [MongoDB installation and user tasks](ansible/roles/mongodb/tasks/main.yml)
- [MongoDB restart handler](ansible/roles/mongodb/handlers/main.yml)

### Deployment helper

- [Deployment script](scripts/deploy.sh)

## Known issues to resolve

These are blockers or security gaps visible in the current files; fix and validate them before treating the assignment as complete:

1. `terraform/shared.tf` and `terraform/ec2.tf` both declare `data.aws_ami.ubuntu`, which Terraform does not allow in the same module. Also, `providers.tf` references `var.aws_region`, but that variable is not declared. The example tfvars includes other variables that are not declared, and its `admin_ip` example already ends in `/32` even though the security group adds `/32` itself.
2. `ec2.tf` reads an SSH public key from `~/.ssh/travel-memory-key.pub`, while `shared.tf` separately creates a different key pair and writes a private key into the Terraform directory. Choose one key management approach and make the inventory use the corresponding private key safely.
3. `deploy.sh` requests `db_private_ip` and `ssh_private_key_path` Terraform outputs, but the declared output is named `database_private_ip` and there is no `ssh_private_key_path` output. This prevents the helper from completing as written.
4. The checked-in Ansible inventory contains fixed IP addresses and a machine-specific private-key path. The database passwords now come from the controller environment variables `MONGO_ROOT_PASSWORD` and `MONGO_APP_PASSWORD`; set them before deployment and do not commit their values. Replace the fixed inventory with generated inventory before deploying elsewhere.
5. The application is configured for backend port `3001`, and the frontend points to that port, but the web security group allows ports `80` and `3000`, not `3001`. Port `80` also has no configured Nginx service behind it; Nginx is described as planned in the README history, but there is no Nginx Ansible role.
6. The MongoDB role binds to `0.0.0.0` and creates users, but it does not enable `security.authorization` in `/etc/mongod.conf`. Creating users alone does not enforce authentication.
7. The README and task list call for host firewall and root SSH-login hardening, but no Ansible tasks implement these. PM2 process startup on reboot also needs configuring if the app should survive an instance restart.

## Running the deployment

The workflow is intended to use Terraform first, then Ansible. **Do not run the current helper as-is:** resolve the known Terraform/output/secret issues above first, and inspect the Terraform plan before creating AWS resources.

The deploy helper requires these secrets in its environment; use unique values and keep them out of shell history and source control:

```bash
export MONGO_ROOT_PASSWORD='choose-a-unique-root-password'
export MONGO_APP_PASSWORD='choose-a-unique-app-password'
```

The intended manual steps after those fixes are:

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Set the AWS region, administrator public IP, key settings, and other declared variables.
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Then populate the Ansible inventory and protected variables from the actual Terraform outputs and run:

```bash
cd ../ansible
ansible-playbook site.yml
```

After validation, use `terraform destroy` when the temporary AWS infrastructure is no longer needed.

## Remaining deliverables

To finish the assignment, complete and verify the infrastructure and application deployment, then add:

- A detailed report documenting the actual implementation and the React, Express, MongoDB, and AWS network flow.
- Screenshots or a video demonstrating the working deployed application.
- A text, Word, or PDF file containing the GitHub repository URL for Vlearn submission.

Update this README after deployment with the verified architecture details, exact access URL (without credentials), test evidence, and any known limitations. Never commit private keys, Terraform state, `.env` files, or unencrypted credentials.

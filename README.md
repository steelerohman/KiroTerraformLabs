# Cisco CML 2.8 — Three-Router Terraform Lab

Terraform configuration that creates a three-router IOSv topology on a Cisco Modeling Labs 2.8 controller.

```
R1 (iosv) ── Gi0/0 ↔ Gi0/0 ── R2 (iosv) ── Gi0/1 ↔ Gi0/0 ── R3 (iosv)
10.0.12.1                      10.0.12.2 / 10.0.23.1           10.0.23.2
```

OSPF area 0 runs across both links so all three routers reach each other.

---

## Prerequisites

### On Windows 11 (host)

- WSL2 with Ubuntu installed (`wsl --install`)
- Git for Windows (optional — WSL Git works fine too)

### Inside WSL Ubuntu

Install Terraform:

```bash
# Add the HashiCorp apt repository
wget -O- https://apt.releases.hashicorp.com/gpg | \
  sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] \
  https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
  sudo tee /etc/apt/sources.list.d/hashicorp.list

sudo apt update && sudo apt install -y terraform

# Verify
terraform version   # should show >= 1.0
```

### CML controller

- CML 2.8 must be running and reachable from your WSL Ubuntu instance.
- You need a CML account with permission to create labs.
- The `iosv` node definition must be installed on the controller.

---

## Setup

### 1. Access the project from WSL

Windows drives are mounted under `/mnt/c` in WSL:

```bash
cd "/mnt/c/Users/sruss/Kiro/Network Labs"
```

### 2. Create your credentials file

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and fill in your CML controller address and credentials.  
`terraform.tfvars` is listed in `.gitignore` and will not be committed.

```hcl
cml_address     = "https://192.168.1.100"   # your CML IP or hostname
cml_username    = "admin"
cml_password    = "your-password"
cml_skip_verify = true                       # false if you have a trusted cert
```

### 3. Initialise Terraform

Downloads the `CiscoDevNet/cml2` provider (~0.8.5) from the Terraform Registry:

```bash
terraform init
```

Expected output includes: *"Terraform has been successfully initialized"*

---

## Deployment

### Validate configuration

Checks syntax and variable references without contacting CML:

```bash
terraform validate
```

### Preview changes

Shows exactly what Terraform will create. No changes are made:

```bash
terraform plan
```

Review the output. You should see one lab, three nodes, two links, and one lifecycle resource planned for creation.

### Apply (create the lab)

```bash
terraform apply
```

Terraform prompts for confirmation. Type `yes` to proceed.

After apply the lab exists in CML with all three routers in `DEFINED_ON_CORE` state (topology present, nodes powered off).

---

## Starting the lab

The lifecycle resource defaults to `DEFINED_ON_CORE` (safe — no routers are booted until you explicitly start them).

To boot the routers, edit `main.tf`:

```hcl
resource "cml2_lifecycle" "three_router" {
  ...
  state = "STARTED"   # change from "DEFINED_ON_CORE"
  ...
}
```

Then apply:

```bash
terraform apply
```

IOSv takes roughly 60–90 seconds to boot and load the startup config.

---

## Stopping the lab

Change `state` back to `DEFINED_ON_CORE` and apply:

```bash
# Edit main.tf: state = "DEFINED_ON_CORE"
terraform apply
```

---

## Destroying the lab

Removes the lab and all its nodes from CML entirely:

```bash
terraform destroy
```

Terraform prompts for confirmation before proceeding.

---

## Listing available images

To see which node definitions are installed on your controller, add this
temporary block to `main.tf`, run `terraform apply`, and check the output:

```hcl
data "cml2_images" "all" {}

output "available_images" {
  value = data.cml2_images.all.node_definitions
}
```

Remove the block after you have the information you need.

---

## File reference

| File | Purpose |
|------|---------|
| `providers.tf` | Terraform and provider version requirements, provider configuration |
| `variables.tf` | Variable declarations with types and descriptions |
| `main.tf` | Lab, node, link, and lifecycle resources |
| `outputs.tf` | Values printed after apply (lab ID, state, node IDs) |
| `terraform.tfvars.example` | Template for your credentials file |
| `terraform.tfvars` | Your actual credentials — **never commit this file** |
| `.gitignore` | Excludes state files and tfvars from Git |

---

## Troubleshooting

### `Error: unable to connect to CML controller`
- Check `cml_address` is reachable from WSL: `curl -k https://<your-cml-ip>/api/v0/authok`
- Confirm `cml_skip_verify = true` if using a self-signed certificate.

### `Error: 401 Unauthorized`
- Verify `cml_username` and `cml_password` in `terraform.tfvars`.
- Confirm the account exists and is active in the CML UI.

### `Error: node definition "iosv" not found`
- The `iosv` image is not installed on your controller.
- Use the listing method above to find the correct `nodedefinition` value and update `node_definition` in `terraform.tfvars`.

### `terraform init` fails with registry errors
- Check your WSL instance has internet access: `curl https://registry.terraform.io`
- If behind a proxy, set `HTTPS_PROXY` before running `terraform init`.

### Provider version conflict
- This configuration pins the provider at `~> 0.8.5` for CML 2.8 compatibility.
- Do not upgrade the provider past 0.8.x without first upgrading CML to 2.9+.

### Nodes show `DEFINED_ON_CORE` but do not start
- Confirm `state = "STARTED"` in the `cml2_lifecycle` resource and re-apply.
- Check that your CML license allows the number of nodes you are starting (CML-Free: 5 node limit).

---

## IP addressing reference

| Link | Node A | Interface | IP | Node B | Interface | IP |
|------|--------|-----------|-----|--------|-----------|-----|
| R1–R2 | R1 | Gi0/0 | 10.0.12.1/24 | R2 | Gi0/0 | 10.0.12.2/24 |
| R2–R3 | R2 | Gi0/1 | 10.0.23.1/24 | R3 | Gi0/0 | 10.0.23.2/24 |

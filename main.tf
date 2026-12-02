################################################################################
# main.tf — Milestone 4: Build Network Topologies
#
# Changes from Milestone 3:
#   - Added cml2_link resources connecting all three routers to SW1.
#
# Milestone 1, 2, and 3 work retained:
#   - cml2_system data source (connectivity check).
#   - cml2_lab resource (lab container).
#   - cml2_node resources R1, R2, R3, SW1.
#
# Topology:
#   R1 Gi0/0 ↔ SW1 Gi0/0
#   R2 Gi0/0 ↔ SW1 Gi0/1
#   R3 Gi0/0 ↔ SW1 Gi0/2
#
# Next milestone (Milestone 5) will add startup configurations to each node.
################################################################################

# ---------------------------------------------------------------------------
# cml2_system: connectivity and authentication check (Milestone 1)
# ---------------------------------------------------------------------------

data "cml2_system" "controller" {}

# ---------------------------------------------------------------------------
# cml2_lab: lab container (Milestone 2)
# ---------------------------------------------------------------------------

resource "cml2_lab" "this" {
  title       = var.lab_title
  description = var.lab_description

  notes = <<-EOT
    # ${var.lab_title}

    This lab is managed by Terraform. Do not edit the topology manually —
    any manual changes will be overwritten on the next `terraform apply`.

    Controller version at creation: ${data.cml2_system.controller.version}
  EOT
}

# ---------------------------------------------------------------------------
# cml2_node: network devices (Milestone 3)
#
# Arguments common to all nodes:
#   lab_id         — the lab this node belongs to.
#   label          — display name shown on the CML canvas.
#   nodedefinition — the image type. Must match an installed definition.
#   ram            — memory in MB allocated to the node's VM.
#   x / y          — canvas position in pixels, relative to canvas centre.
#                    Arranged here so links in Milestone 4 form a clean
#                    triangle-and-switch layout.
#
# No configuration is set at this milestone — that is added in Milestone 5.
# No links are created — that is Milestone 4.
# ---------------------------------------------------------------------------

# R1 — IOSv router, top-left of canvas
resource "cml2_node" "r1" {
  lab_id         = cml2_lab.this.id
  label          = "R1"
  nodedefinition = var.router_definition
  ram            = var.router_ram
  x              = -200
  y              = -100
}

# R2 — IOSv router, top-right of canvas
resource "cml2_node" "r2" {
  lab_id         = cml2_lab.this.id
  label          = "R2"
  nodedefinition = var.router_definition
  ram            = var.router_ram
  x              = 200
  y              = -100
}

# R3 — IOSv router, bottom-centre of canvas
resource "cml2_node" "r3" {
  lab_id         = cml2_lab.this.id
  label          = "R3"
  nodedefinition = var.router_definition
  ram            = var.router_ram
  x              = 0
  y              = 150
}

# SW1 — IOSvL2 switch, centre of canvas, between the three routers
resource "cml2_node" "sw1" {
  lab_id         = cml2_lab.this.id
  label          = "SW1"
  nodedefinition = var.switch_definition
  ram            = var.switch_ram
  x              = 0
  y              = 0
}

# ---------------------------------------------------------------------------
# cml2_link: connections between devices (Milestone 4)
#
# Each link is a virtual cable between two interface slots on two nodes.
#
# Arguments:
#   lab_id — the lab both nodes belong to.
#   node_a — resource ID of the first node.
#   node_b — resource ID of the second node.
#   slot_a — interface index on node_a (0-based). Slot 0 = Gi0/0 on IOSv.
#   slot_b — interface index on node_b (0-based).
#
# Interface slot numbering:
#   IOSv  — slot 0 = GigabitEthernet0/0, slot 1 = Gi0/1, etc.
#   IOSvL2 — slot 0 = GigabitEthernet0/0, slot 1 = Gi0/1, etc.
#
# All three routers connect to SW1. Each router uses its Gi0/0 (slot 0).
# SW1 uses Gi0/0, Gi0/1, and Gi0/2 for the three uplinks.
# ---------------------------------------------------------------------------

# R1 Gi0/0 ↔ SW1 Gi0/0
resource "cml2_link" "r1_sw1" {
  lab_id = cml2_lab.this.id
  node_a = cml2_node.r1.id
  node_b = cml2_node.sw1.id
  slot_a = 0 # R1  GigabitEthernet0/0
  slot_b = 0 # SW1 GigabitEthernet0/0
}

# R2 Gi0/0 ↔ SW1 Gi0/1
resource "cml2_link" "r2_sw1" {
  lab_id = cml2_lab.this.id
  node_a = cml2_node.r2.id
  node_b = cml2_node.sw1.id
  slot_a = 0 # R2  GigabitEthernet0/0
  slot_b = 1 # SW1 GigabitEthernet0/1
}

# R3 Gi0/0 ↔ SW1 Gi0/2
resource "cml2_link" "r3_sw1" {
  lab_id = cml2_lab.this.id
  node_a = cml2_node.r3.id
  node_b = cml2_node.sw1.id
  slot_a = 0 # R3  GigabitEthernet0/0
  slot_b = 2 # SW1 GigabitEthernet0/2
}

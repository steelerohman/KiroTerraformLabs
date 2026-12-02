################################################################################
# outputs.tf — Milestone 4: Build Network Topologies
#
# Changes from Milestone 3:
#   - Added link_ids output for all three links.
#
# Milestone 1, 2, and 3 outputs retained.
################################################################################

# ---------------------------------------------------------------------------
# Milestone 1 outputs — connectivity check
# ---------------------------------------------------------------------------

output "controller_version" {
  description = "CML controller software version returned by the API."
  value       = data.cml2_system.controller.version
}

output "controller_ready" {
  description = "Whether the CML controller reports itself as ready."
  value       = data.cml2_system.controller.ready
}

# ---------------------------------------------------------------------------
# Milestone 2 outputs — lab
# ---------------------------------------------------------------------------

output "lab_id" {
  description = "Unique CML lab ID assigned at creation."
  value       = cml2_lab.this.id
}

output "lab_title" {
  description = "Display title of the created lab."
  value       = cml2_lab.this.title
}

# ---------------------------------------------------------------------------
# Milestone 3 outputs — nodes
# ---------------------------------------------------------------------------

# Node IDs are the unique identifiers CML assigns to each device.
# These are useful for direct API calls or for referencing nodes in
# scripts. They also confirm that all four devices were created.
output "node_ids" {
  description = "CML node IDs for each device in the lab."
  value = {
    R1  = cml2_node.r1.id
    R2  = cml2_node.r2.id
    R3  = cml2_node.r3.id
    SW1 = cml2_node.sw1.id
  }
}

# ---------------------------------------------------------------------------
# Milestone 4 outputs — links
# ---------------------------------------------------------------------------

# Link IDs confirm each virtual cable was created and show which
# connection maps to which CML link ID.
output "link_ids" {
  description = "CML link IDs for each connection in the topology."
  value = {
    R1_SW1 = cml2_link.r1_sw1.id
    R2_SW1 = cml2_link.r2_sw1.id
    R3_SW1 = cml2_link.r3_sw1.id
  }
}

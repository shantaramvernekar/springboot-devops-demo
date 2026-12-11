package main

import rego.v1

is_deployment if input.kind == "Deployment"

containers contains c if {
	is_deployment
	some c in input.spec.template.spec.containers
}

deny contains "pod must set securityContext.runAsNonRoot" if {
	is_deployment
	not input.spec.template.spec.securityContext.runAsNonRoot
}

deny contains msg if {
	some c in containers
	object.get(c, ["securityContext", "allowPrivilegeEscalation"], true) != false
	msg := sprintf("container %s must set allowPrivilegeEscalation: false", [c.name])
}

deny contains msg if {
	some c in containers
	not c.securityContext.readOnlyRootFilesystem
	msg := sprintf("container %s must use a read-only root filesystem", [c.name])
}

deny contains msg if {
	some c in containers
	not "ALL" in object.get(c, ["securityContext", "capabilities", "drop"], [])
	msg := sprintf("container %s must drop ALL capabilities", [c.name])
}

deny contains msg if {
	some c in containers
	some kind in ["requests", "limits"]
	some res in ["cpu", "memory"]
	not c.resources[kind][res]
	msg := sprintf("container %s must set resources.%s.%s", [c.name, kind, res])
}

deny contains msg if {
	some c in containers
	some probe in ["livenessProbe", "readinessProbe"]
	not c[probe]
	msg := sprintf("container %s must define %s", [c.name, probe])
}

deny contains msg if {
	some c in containers
	not pinned(c.image)
	msg := sprintf("container %s must use a digest or an explicit tag other than latest: %s", [c.name, c.image])
}

deny contains msg if {
	input.kind in ["Deployment", "Service"]
	not input.metadata.labels["app.kubernetes.io/name"]
	msg := sprintf("%s %s must have the label app.kubernetes.io/name", [input.kind, input.metadata.name])
}

pinned(image) if contains(image, "@sha256:")

pinned(image) if {
	not contains(image, "@")
	regex.match(`:[^/:]+$`, image)
	not endswith(image, ":latest")
}

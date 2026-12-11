package main

import rego.v1

good := {
	"kind": "Deployment",
	"metadata": {"name": "app", "labels": {"app.kubernetes.io/name": "app"}},
	"spec": {"template": {"spec": {
		"securityContext": {"runAsNonRoot": true},
		"containers": [{
			"name": "app",
			"image": "ghcr.io/acme/app@sha256:abc",
			"securityContext": {
				"allowPrivilegeEscalation": false,
				"readOnlyRootFilesystem": true,
				"capabilities": {"drop": ["ALL"]},
			},
			"resources": {"requests": {"cpu": "1", "memory": "1Gi"}, "limits": {"cpu": "1", "memory": "1Gi"}},
			"livenessProbe": {},
			"readinessProbe": {},
		}],
	}}},
}

test_good_deployment_passes if {
	count(deny) == 0 with input as good
}

test_latest_tag_is_denied if {
	bad := json.patch(good, [{"op": "replace", "path": "/spec/template/spec/containers/0/image", "value": "app:latest"}])
	count(deny) == 1 with input as bad
}

test_untagged_image_is_denied if {
	bad := json.patch(good, [{"op": "replace", "path": "/spec/template/spec/containers/0/image", "value": "localhost:5000/app"}])
	count(deny) == 1 with input as bad
}

test_missing_limits_are_denied if {
	bad := json.patch(good, [{"op": "remove", "path": "/spec/template/spec/containers/0/resources/limits"}])
	count(deny) == 2 with input as bad
}

test_missing_security_context_is_denied if {
	bad := json.patch(good, [{"op": "remove", "path": "/spec/template/spec/containers/0/securityContext"}])
	count(deny) == 3 with input as bad
}

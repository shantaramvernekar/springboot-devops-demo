package dockerfile

import rego.v1

deny contains msg if {
	some i in input
	i.Cmd == "from"
	image := i.Value[0]
	not contains(image, "@sha256:")
	msg := sprintf("base image must be pinned by digest: %s", [image])
}

deny contains "ADD is not allowed, use COPY" if {
	some i in input
	i.Cmd == "add"
}

# The last USER instruction decides who the container runs as
deny contains "the image must switch to a non-root USER" if {
	users := [i.Value[0] | some i in input; i.Cmd == "user"]
	not non_root(users)
}

non_root(users) if {
	last := users[count(users) - 1]
	not startswith(last, "root")
	not startswith(last, "0")
}

package main

admin_ports := {22, 3389}

open_to_internet(rule) if rule.cidr_ipv4 == "0.0.0.0/0"

open_to_internet(rule) if rule.cidr_ipv6 == "::/0"

# No SSH or RDP from anywhere.
deny contains msg if {
	some rc in changed
	rc.type == "aws_vpc_security_group_ingress_rule"
	rule := rc.change.after
	open_to_internet(rule)
	rule.ip_protocol in {"tcp", "6"}
	some port in admin_ports
	rule.from_port <= port
	port <= rule.to_port
	msg := sprintf("%s: port %d is open to the internet", [rc.address, port])
}

# No "all traffic" rules from anywhere.
deny contains msg if {
	some rc in changed
	rc.type == "aws_vpc_security_group_ingress_rule"
	rule := rc.change.after
	open_to_internet(rule)
	rule.ip_protocol == "-1"
	msg := sprintf("%s: all traffic is open to the internet", [rc.address])
}

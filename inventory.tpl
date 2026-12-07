[k8s]
%{ for node in nodes ~}
${node.name} ansible_host=${length(node.ipv4_addresses) > 1 ? node.ipv4_addresses[1][0] : "pending"}
%{ endfor ~}

[k8s:vars]
ansible_user=root
ansible_ssh_private_key_file=~/.ssh/id_ed25519
ansible_python_interpreter=/usr/bin/python3

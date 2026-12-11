[web]
%{ for idx, vm in web_hosts ~}
${vm.hostname} ansible_host=${vm.ip} ansible_user=ubuntu ansible_ssh_private_key_file=${ssh_key_path}
%{ endfor ~}

[web:vars]
ansible_python_interpreter=/usr/bin/python3
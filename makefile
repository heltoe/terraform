.PHONY: plan apply destroy provision all clean

TF_DIR = terraform
ANSIBLE_DIR = ansible

all: apply provision

plan:
	cd $(TF_DIR) && terraform fmt && terraform validate
	cd $(TF_DIR) && terraform plan

apply:
	cd $(TF_DIR) && terraform apply -auto-approve -parallelism=1

destroy:
	cd $(TF_DIR) && terraform destroy -auto-approve

provision:
	cd $(ANSIBLE_DIR) && ansible-playbook -i inventory.ini playbook.yml --private-key ~/.ssh/id_rsa

# Полный цикл: поднять + настроить
deploy: apply provision

# Удалить всё
teardown: destroy
	rm -f $(ANSIBLE_DIR)/inventory.ini

clean: teardown
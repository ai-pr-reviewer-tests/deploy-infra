.PHONY: plan apply deploy-helm fmt validate

plan:
	cd terraform && terraform init && terraform plan -var-file=envs/staging.tfvars

apply:
	cd terraform && terraform init && terraform apply -var-file=envs/staging.tfvars

deploy-helm:
	bash scripts/deploy.sh staging latest

fmt:
	terraform fmt -recursive terraform/

validate:
	cd terraform && terraform init -backend=false && terraform validate
	helm lint helm/payments-api/

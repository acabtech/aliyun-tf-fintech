.PHONY: fmt test tf-fmt tf-init tf-validate validate docs-serve docs-build

fmt:
	cd app && gofmt -w .

test:
	cd app && go test ./...

tf-fmt:
	cd terraform && terraform fmt -recursive

tf-init:
	cd terraform/envs/prod && terraform init

tf-validate:
	cd terraform/envs/prod && terraform validate

validate:
	./scripts/validate.sh

docs-serve:
	mkdocs serve

docs-build:
	mkdocs build --strict

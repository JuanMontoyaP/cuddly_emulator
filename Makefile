.DEFAULT_GOAL:=help

# Detect host architecture
UNAME_M := $(shell uname -m)
ARCH ?= aarch64
ifeq ($(UNAME_M),x86_64)
	ARCH := x86_64
endif

# Port for the AWS Emulator Docker container
PORT ?= 9297

.PHONY: help build run clean

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"} \
		/^[a-zA-Z0-9_-]+:.*##/ { \
			printf "\033[36m%-25s\033[0m %s\n", $$1, $$2 \
		}' $(MAKEFILE_LIST)

build: ## Build the AWS Emulator Docker image
	docker build --build-arg ARCH=$(ARCH) -t aws-emulator .

run: ## Run the AWS Emulator Docker container
	@mkdir -p "$(HOME)/.aws/emulator"
	@docker run --rm -d --name aws-emulator --user "$$(id -u):$$(id -g)" --memory=2g --memory-swap=2g -p 127.0.0.1:$(PORT):$(PORT) \
	  -e HOME="$(HOME)" -v "$(HOME)/.aws/emulator:$(HOME)/.aws/emulator" \
	  aws-emulator -p $(PORT)

test: ## Test the AWS Emulator Docker container
	export AWS_ENDPOINT_URL=https://127.0.0.1:9297
	export AWS_SHARED_CREDENTIALS_FILE=~/.aws/emulator/9297/emulator_credentials
	export AWS_CONFIG_FILE=~/.aws/emulator/9297/config
	export AWS_CA_BUNDLE=~/.aws/emulator/9297/ca.pem
	export AWS_EC2_METADATA_DISABLED=true
	export AWS_DISABLE_HOST_PREFIX_INJECTION=true
	export AWS_REGION=us-east-1
	export AWS_DEFAULT_REGION=us-east-1

clean: ## Stop and remove the AWS Emulator Docker container
	@docker stop aws-emulator 2>/dev/null || true

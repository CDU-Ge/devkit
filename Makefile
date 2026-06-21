IMAGE_NAME ?= devkit
TAG ?= latest
IMAGE ?= $(IMAGE_NAME):$(TAG)
REGISTRY ?= registry.vincentge.top
REMOTE_PREFIX ?= cdulabs
REMOTE_IMAGE ?= $(REGISTRY)/$(REMOTE_PREFIX)/$(IMAGE_NAME):$(TAG)
DOCKER ?= docker
DOCKERFILE ?= Dockerfile
CONTEXT ?= .
PLATFORM ?=

BUILD_ARGS := \
	$(if $(APT_CACHE_PROXY),--build-arg APT_CACHE_PROXY=$(APT_CACHE_PROXY)) \
	$(if $(BUN_REGISTRY),--build-arg BUN_REGISTRY=$(BUN_REGISTRY)) \
	$(if $(HTTP_PROXY),--build-arg HTTP_PROXY=$(HTTP_PROXY)) \
	$(if $(HTTPS_PROXY),--build-arg HTTPS_PROXY=$(HTTPS_PROXY)) \
	$(if $(NO_PROXY),--build-arg NO_PROXY=$(NO_PROXY)) \
	$(if $(http_proxy),--build-arg http_proxy=$(http_proxy)) \
	$(if $(https_proxy),--build-arg https_proxy=$(https_proxy)) \
	$(if $(no_proxy),--build-arg no_proxy=$(no_proxy))

DOCKER_ENV := \
	DOCKER_BUILDKIT=1 \
	$(if $(HTTP_PROXY),HTTP_PROXY=$(HTTP_PROXY)) \
	$(if $(HTTPS_PROXY),HTTPS_PROXY=$(HTTPS_PROXY)) \
	$(if $(NO_PROXY),NO_PROXY=$(NO_PROXY)) \
	$(if $(http_proxy),http_proxy=$(http_proxy)) \
	$(if $(https_proxy),https_proxy=$(https_proxy)) \
	$(if $(no_proxy),no_proxy=$(no_proxy))

PLATFORM_ARG := $(if $(PLATFORM),--platform $(PLATFORM))

.PHONY: build build-no-cache publish push print-build-args

build:
	$(DOCKER_ENV) $(DOCKER) build $(PLATFORM_ARG) -f $(DOCKERFILE) -t $(IMAGE) $(BUILD_ARGS) $(CONTEXT)

build-no-cache:
	$(DOCKER_ENV) $(DOCKER) build --no-cache $(PLATFORM_ARG) -f $(DOCKERFILE) -t $(IMAGE) $(BUILD_ARGS) $(CONTEXT)

publish: push

push:
	$(DOCKER) tag $(IMAGE) $(REMOTE_IMAGE)
	$(DOCKER) push $(REMOTE_IMAGE)

print-build-args:
	@printf '%s\n' "$(BUILD_ARGS)"

IMAGE_TAG := $(IMAGE_TAG)
IMAGE := mobiledevops/android-sdk-image
CHROME ?= /Applications/Google Chrome.app/Contents/MacOS/Google Chrome

release:
	docker buildx build --platform linux/amd64,linux/arm64 \
		-t $(IMAGE):latest -t $(IMAGE):$(IMAGE_TAG) --push .

build:
	docker build -t $(IMAGE) .

test: build
	docker run --rm -v "$(CURDIR)/test:/src:ro" $(IMAGE) bash /src/run.sh

run:
	docker run -it --rm $(IMAGE) /bin/bash

social-preview:
	"$(CHROME)" --headless=new --hide-scrollbars --window-size=1280,640 --virtual-time-budget=5000 \
		--screenshot="$(CURDIR)/docs/images/social-preview.png" "file://$(CURDIR)/docs/images/social-preview.html"

.PHONY: release build test run social-preview

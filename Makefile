PROJECT ?= timetable-252615
SERVICE ?= timetable-pdf
REGION  ?= europe-north1
IMAGE   ?= $(REGION)-docker.pkg.dev/$(PROJECT)/timetable/$(SERVICE):latest

.PHONY: build deploy clear-cache

build:
	./build.sh

# Cloud Run resolves the tag to a digest at deploy time, so this always rolls
# out the image build just pushed. Env vars and other service settings are kept.
deploy: build
	gcloud run deploy $(SERVICE) \
		--project $(PROJECT) \
		--region $(REGION) \
		--image $(IMAGE) \
		--platform managed
	gcloud run services describe $(SERVICE) \
		--project $(PROJECT) --region $(REGION) \
		--format 'value(status.url,status.latestReadyRevisionName)'
	$(MAKE) clear-cache

# Purge responses tagged Cache-Tag: svg and pdf (both services share the zone); a full purge would drop other hosts in the zone.
CLOUDFLARE_CACHE_CLEAR_URL ?= https://drop-cloudflare-cache-1041251696619.us-central1.run.app
clear-cache:
	for tag in svg pdf; do curl -sS "$(CLOUDFLARE_CACHE_CLEAR_URL)?tags=$$tag"; done

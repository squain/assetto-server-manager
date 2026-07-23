VERSION?=unstable
ifeq ($(VERSION),)
VERSION := "unstable"
endif

GOLANGCI_LINT_VERSION := 2.12.2

all: clean vet test assets build

install-linter:
	$$(go env GOPATH)/bin/golangci-lint version 2>/dev/null | grep -q "version $(GOLANGCI_LINT_VERSION) " || \
		go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@v$(GOLANGCI_LINT_VERSION)

clean:
	rm -rf changelog_embed.go
	$(MAKE) -C cmd/server-manager clean

test:
	mkdir -p cmd/server-manager/assetto/cfg
	mkdir -p cmd/server-manager/assetto/results
	cp -R fixtures/results/*.json cmd/server-manager/assetto/results
	go test -race

vet: install-linter generate
	go vet ./...
	$$(go env GOPATH)/bin/golangci-lint run ./...

generate:
	go generate ./...

assets:
	$(MAKE) -C cmd/server-manager assets

asset-embed: generate
	$(MAKE) -C cmd/server-manager asset-embed

build:
	$(MAKE) -C cmd/server-manager build

deploy: clean generate
	$(MAKE) -C cmd/server-manager deploy

run:
	$(MAKE) -C cmd/server-manager run

docker:
	docker build --build-arg SM_VERSION=${VERSION} -t seejy/assetto-server-manager:${VERSION} .
	docker push seejy/assetto-server-manager:${VERSION}
ifneq ("${VERSION}", "unstable")
	docker tag seejy/assetto-server-manager:${VERSION} seejy/assetto-server-manager:latest
	docker push seejy/assetto-server-manager:latest
endif

BUF_VERSION := v1.76.0
PROTOC_GEN_GO_VERSION := v1.36.11
PROTOC_GEN_GO_GRPC_VERSION := v1.6.1

.PHONY: tools clean-generated generate format lint breaking check-generated test

tools:
	go install github.com/bufbuild/buf/cmd/buf@$(BUF_VERSION)
	go install google.golang.org/protobuf/cmd/protoc-gen-go@$(PROTOC_GEN_GO_VERSION)
	go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@$(PROTOC_GEN_GO_GRPC_VERSION)

clean-generated:
	rm -rf pkg/pb

generate: clean-generated
	buf generate

format:
	buf format -w proto

lint:
	buf lint

breaking:
	buf breaking --against '.git#ref=refs/remotes/origin/main,subdir=proto'

check-generated: generate
	test -z "$$(git status --porcelain --untracked-files=all -- pkg/pb)"

test:
	go test ./...

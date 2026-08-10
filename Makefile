.PHONY: build test test-action

build:
	docker build -t stellwerk-labs/semantic-release-action .

test:
	./test/outputs_test.sh

test-action: build
	docker run --rm -it \
		-e GITHUB_OUTPUT=/dev/null \
		-e GITHUB_REF=test \
		-e GITHUB_SERVER_URL=https://github.com \
		-e GITHUB_REPOSITORY=stellwerk-labs/semantic-release-action \
		-v $(PWD):/github/workspace \
		-w /github/workspace \
		stellwerk-labs/semantic-release-action $(GITHUB_TOKEN)

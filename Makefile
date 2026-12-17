# The same commands CI runs, so a green `make check` locally means a green PR.
# Builds are unsigned, like CI, so they work without an Apple developer account.

PROJECT := -project ClipVeil.xcodeproj -scheme ClipVeil CODE_SIGNING_ALLOWED=NO
SWIFT_SOURCES := App AppTests CLI \
    $(wildcard Packages/*/Package.swift) $(wildcard Packages/*/Sources) $(wildcard Packages/*/Tests)

.PHONY: check test build lint format

## check: everything CI runs
check: lint test build

## test: every test, app and packages, through the Xcode scheme
test:
	xcodebuild test $(PROJECT) -destination 'platform=macOS,arch=arm64'

## build: the app in Release
build:
	xcodebuild build $(PROJECT) -configuration Release -destination 'generic/platform=macOS' -quiet

## lint: check formatting with swift-format
lint:
	xcrun swift-format lint --strict --recursive $(SWIFT_SOURCES)

## format: fix formatting in place
format:
	xcrun swift-format format --in-place --recursive $(SWIFT_SOURCES)

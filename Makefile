# The same commands CI runs, so a green `make check` locally means a green PR.
# No Apple developer account needed.

PROJECT := -project ClipVeil.xcodeproj -scheme ClipVeil
SWIFT_SOURCES := App AppTests CLI \
    $(wildcard Packages/*/Package.swift) $(wildcard Packages/*/Sources) $(wildcard Packages/*/Tests)

.PHONY: check test build lint format

## check: everything CI runs
check: lint test build

## test: every test, app and packages, through the Xcode scheme
## Signed (ad hoc without a team), because the App Sandbox only applies to signed builds.
test:
	xcodebuild test $(PROJECT) -destination 'platform=macOS,arch=arm64'

## build: the app in Release, unsigned
build:
	xcodebuild build $(PROJECT) -configuration Release -destination 'generic/platform=macOS' CODE_SIGNING_ALLOWED=NO -quiet

## lint: check formatting with swift-format
lint:
	xcrun swift-format lint --strict --recursive $(SWIFT_SOURCES)

## format: fix formatting in place
format:
	xcrun swift-format format --in-place --recursive $(SWIFT_SOURCES)

.PHONY: example

example: ## Generate the example app workspace via Tuist (then open Example/InspectorKitExample.xcworkspace)
	cd Example && tuist install && tuist generate --no-open

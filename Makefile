.PHONY: help generate format analyze test coverage build clean integration-test github-export

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

generate: ## Run code generation (freezed, riverpod)
	dart run build_runner build --delete-conflicting-outputs

generate-watch: ## Run code generation in watch mode
	dart run build_runner watch --delete-conflicting-outputs

format: ## Format all Dart files
	dart format lib test

format-check: ## Check formatting without modifying files
	dart format --output=none --set-exit-if-changed lib test

analyze: ## Run static analysis
	flutter analyze

test: ## Run all tests
	flutter test

coverage: ## Run tests with coverage and generate report
	flutter test --coverage
	genhtml coverage/lcov.info -o coverage/html
	@echo "Coverage report: coverage/html/index.html"

coverage-check: ## Run tests with coverage and fail if below threshold (generated *.g.dart excluded)
	flutter test --coverage
	@awk -v threshold=80 ' \
		/^SF:/ { file = $$0; sub("^SF:", "", file); skip = (file ~ /\.g\.dart$$/) } \
		!skip && /^LF:/ { lf += substr($$0, 4) } \
		!skip && /^LH:/ { lh += substr($$0, 4) } \
		END { \
			pct = (lf > 0) ? (lh * 100.0 / lf) : 0; \
			printf "Coverage: %.2f%% (%d/%d lines, generated *.g.dart excluded)\n", pct, lh, lf; \
			if (pct < threshold) { \
				printf "Coverage %.2f%% is below threshold %d%%\n", pct, threshold; \
				exit 1; \
			} \
		}' coverage/lcov.info

INTEGRATION_TEST_DEVICE ?= emulator-5554

integration-test: ## Run on-device E2E suite (requires a running emulator/device)
	# Each `flutter test <file>` invocation does its own clean
	# uninstall+install of the APK, wiping any previously-granted runtime
	# permission. So each test FILE (not just the whole target) needs its
	# own run of the grant script, which opens a single adb connection and
	# retries `pm grant` in an ON-DEVICE loop (no repeated host-side adb
	# process spawning, which was found to contend with flutter test's own
	# adb/VM-service usage) until the freshly-installed app accepts the
	# grant. It races flutter_test's install step; each test file handles
	# the case where the grant hasn't landed yet by the time the app boots
	# (see their "Grant access" fallback, shared via test_helpers.dart).
	for f in integration_test/*_test.dart; do \
		echo "--- $$f ---"; \
		./scripts/grant_test_permissions.sh & \
		flutter test "$$f" -d $(INTEGRATION_TEST_DEVICE) || exit 1; \
	done

github-export: ## Rebuild the public GitHub snapshot (strips CLAUDE.md/openspec/.gitea); prints the push command, does not push
	./scripts/export_github.sh

build-apk: ## Build debug APK to verify compilation
	flutter build apk --debug

build-web: ## Build web to verify compilation
	flutter build web

clean: ## Clean build artifacts
	flutter clean

outdated: ## Check for outdated dependencies
	flutter pub outdated

upgrade: ## Upgrade dependencies
	flutter pub upgrade

# Full quality gate (matches CI)
quality: format-check analyze coverage-check ## Run full quality gate locally

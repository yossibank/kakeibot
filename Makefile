.PHONY: setup open format licenses build test-build test test-model snapshot android-build android-test scenarios verify verify-docs layout-report

SIMULATOR ?= $(shell scripts/find-simulator.sh)
XCBEAUTIFY = $(shell command -v xcbeautify)
BEAUTIFY = $(if $(XCBEAUTIFY),| perl -pe 's/\xe2\x80\x8b//g' | xcbeautify)
XCODE_VERSION = 27
XCODE_CHECK = @reason=$$(scripts/xcode-version.sh $(XCODE_VERSION)) || { echo "NG $$reason"; exit 1; }
XCODEBUILD = xcodebuild -workspace ios/Kakeibot.xcworkspace -scheme Kakeibot
ANY_SIMULATOR = -destination 'generic/platform=iOS Simulator'
ON_SIMULATOR = -destination 'id=$(SIMULATOR)'
CLAUDE_CONFIG ?= $(HOME)/Applications/AI/claude-config
SNAPSHOT ?=
KTLINT_VERSION = 1.8.0
KTLINT = cd android && ktlint --relative '**/*.kt' '**/*.kts' '!**/build/**'
ANDROID_JAVA_HOME ?= /Applications/Android Studio.app/Contents/jbr/Contents/Home
ANDROID_HOME ?= $(HOME)/Library/Android/sdk
GRADLE = env JAVA_HOME="$(ANDROID_JAVA_HOME)" ANDROID_HOME="$(ANDROID_HOME)" android/gradlew -p android --console=plain
CHECKOUT = $(if $(BRANCH),$(shell git worktree list --porcelain | awk '/^worktree / { path = substr($$0, 10) } $$0 == "branch refs/heads/$(BRANCH)" { print path }'),.)

setup:
	brew bundle
	mint bootstrap
	pre-commit install

open:
	@test -n "$(CHECKOUT)" || { echo "$(BRANCH) のワークツリーが無い"; exit 1; }
	open "$(CHECKOUT)/ios/Kakeibot.xcworkspace"

format:
	python3 -I $(CLAUDE_CONFIG)/dotclaude/hooks/swift-layout-check.py --fix $$(git ls-files --cached --others --exclude-standard '*.swift')
	python3 -I $(CLAUDE_CONFIG)/dotclaude/hooks/kotlin-layout-check.py --fix $$(git ls-files --cached --others --exclude-standard '*.kt')
	mint run swiftformat .
	$(KTLINT) --format
	scripts/json-format.sh write

licenses:
	cd ios && mint run --mintfile ../Mintfile LicensePlist --xcworkspace-path Kakeibot.xcworkspace --config-path license_plist.yml --output-path Kakeibot/Settings.bundle --add-version-numbers --add-sources --suppress-opening-directory --fail-if-missing-license --force
	rm -f ios/Kakeibot/Settings.bundle/com.mono0926.LicensePlist.latest_result.txt

build:
	$(XCODE_CHECK)
	set -o pipefail; $(XCODEBUILD) $(ANY_SIMULATOR) build $(BEAUTIFY)

test-build:
	@test -n "$(SIMULATOR)" || { echo "NG iPhone のシミュレーターが無い。SIMULATOR に UDID を渡す"; exit 1; }
	$(XCODE_CHECK)
	set -o pipefail; $(XCODEBUILD) -testPlan Kakeibot $(ON_SIMULATOR) build-for-testing $(BEAUTIFY)

test:
	@test -n "$(SIMULATOR)" || { echo "NG iPhone のシミュレーターが無い。SIMULATOR に UDID を渡す"; exit 1; }
	$(XCODE_CHECK)
	@mkdir -p .build
	set -o pipefail; $(XCODEBUILD) -testPlan Kakeibot $(ON_SIMULATOR) -collect-test-diagnostics never test 2>&1 $(BEAUTIFY) | tee .build/test.log

test-model:
	@test -n "$(SIMULATOR)" || { echo "NG iPhone のシミュレーターが無い。SIMULATOR に UDID を渡す"; exit 1; }
	$(XCODE_CHECK)
	@rm -rf .build/model-test.xcresult .build/model-test
	@mkdir -p .build/model-test
	-set -o pipefail; TEST_RUNNER_KAKEIBOT_MODEL_TESTS=1 $(XCODEBUILD) -testPlan Kakeibot $(ON_SIMULATOR) -collect-test-diagnostics never -resultBundlePath .build/model-test.xcresult -only-testing:FeaturesTests/ReviewCommentWriterAccuracyTests -only-testing:FeaturesTests/ReviewNoteWriterAccuracyTests -only-testing:FeaturesTests/EntryVoiceInterpreterAccuracyTests test >| .build/model-test.log 2>&1
	@xcrun xcresulttool export attachments --path .build/model-test.xcresult --output-path .build/model-test >/dev/null
	@for f in .build/model-test/*.txt; do cat "$$f"; echo; done
	@grep -E '(passed|failed) after' .build/model-test.log | tail -1

snapshot:
	@test -n "$(SNAPSHOT)" || { echo "NG SNAPSHOT に .claude/snapshots/ の下のセットの名前を渡す"; exit 1; }
	$(CLAUDE_CONFIG)/dotclaude/skills/ui-snapshot/scripts/render-snapshots.sh ios/Packages/KakeibotApp .claude/snapshots/$(SNAPSHOT) .build/snapshots/$(SNAPSHOT)

android-build:
	$(GRADLE) :app:assembleDebug

android-test:
	$(GRADLE) :core:test :store:jvmTest :featuremodels:testDebugUnitTest

scenarios:
	@scripts/scenarios-check.py --summary

verify: verify-docs
	@scripts/verify.sh --reset
	scripts/verify.sh spacing-check python3 -I scripts/spacing-check.py
	scripts/verify.sh state-check-test python3 -I scripts/state-check-test.py
	scripts/verify.sh saver-check-test python3 -I scripts/saver-check-test.py
	scripts/verify.sh state-check-tool-test swift test --package-path ios/Tools/StateCheck
	scripts/verify.sh boundary-check-test python3 -I scripts/boundary-check-test.py
	scripts/verify.sh file-split-check-test python3 -I scripts/file-split-check-test.py
	@test -f $(CLAUDE_CONFIG)/dotclaude/hooks/swift-style-check.py || { echo "NG claude-config に swift-style-check が無い: $(CLAUDE_CONFIG)"; exit 1; }
	@ktlint --version | grep -qx 'ktlint version $(KTLINT_VERSION)' || { echo "NG ktlint は $(KTLINT_VERSION) を使う"; exit 1; }
	scripts/verify.sh ktlint sh -c "$(KTLINT)"
	@test -f $(CLAUDE_CONFIG)/dotclaude/hooks/kotlin-style-check.py || { echo "NG claude-config に kotlin-style-check が無い: $(CLAUDE_CONFIG)"; exit 1; }
	scripts/verify.sh kotlin-style python3 -I $(CLAUDE_CONFIG)/dotclaude/hooks/kotlin-style-check.py $$(git ls-files '*.kt')
	scripts/verify.sh swift-style python3 -I $(CLAUDE_CONFIG)/dotclaude/hooks/swift-style-check.py $$(git ls-files '*.swift')
	@test -f $(CLAUDE_CONFIG)/dotclaude/hooks/code-design-check.py || { echo "NG claude-config に code-design-check が無い: $(CLAUDE_CONFIG)"; exit 1; }
	scripts/verify.sh code-design python3 -I $(CLAUDE_CONFIG)/dotclaude/hooks/code-design-check.py $$(git ls-files --cached --others --exclude-standard '*.swift' '*.kt')
	@test -f $(CLAUDE_CONFIG)/dotclaude/hooks/code-check-comments.py || { echo "NG claude-config に code-check-comments が無い: $(CLAUDE_CONFIG)"; exit 1; }
	scripts/verify.sh code-comments python3 -I $(CLAUDE_CONFIG)/dotclaude/hooks/code-check-comments.py $$(git ls-files --cached --others --exclude-standard '*.swift' '*.kt' '*.kts' '*.sh' '*.yml' '*.yaml' '*.toml' Makefile '*/Makefile')
	@test -f $(CLAUDE_CONFIG)/dotclaude/hooks/swift-layout-check.py || { echo "NG claude-config に swift-layout-check が無い: $(CLAUDE_CONFIG)"; exit 1; }
	scripts/verify.sh swift-layout python3 -I $(CLAUDE_CONFIG)/dotclaude/hooks/swift-layout-check.py $$(git ls-files --cached --others --exclude-standard '*.swift')
	@test -f $(CLAUDE_CONFIG)/dotclaude/hooks/kotlin-layout-check.py || { echo "NG claude-config に kotlin-layout-check が無い: $(CLAUDE_CONFIG)"; exit 1; }
	scripts/verify.sh kotlin-layout python3 -I $(CLAUDE_CONFIG)/dotclaude/hooks/kotlin-layout-check.py $$(git ls-files --cached --others --exclude-standard '*.kt')
	scripts/verify.sh features-no-store sh -c '! grep -rnE "^(@testable )?import Store$$" ios/Packages/KakeibotApp/Sources/Features'
	scripts/verify.sh app-feature-no-store sh -c '! grep -rlE "^(@testable )?import Store$$" ios/Packages/KakeibotApp/Sources/AppFeature | grep -vxE "ios/Packages/KakeibotApp/Sources/AppFeature/App/AppModel(\+(Input|Observation|Pro|State|Sync))?\.swift"'
	scripts/verify.sh kit-test swift test --package-path ios/Packages/KakeibotKit
	scripts/verify.sh --xcode $(XCODE_VERSION) app-build scripts/no-warnings.sh $(XCODEBUILD) $(ANY_SIMULATOR) build
	scripts/verify.sh android-test $(GRADLE) :core:test :store:jvmTest :featuremodels:testDebugUnitTest
	scripts/verify.sh android-build $(GRADLE) :app:assembleDebug
	scripts/verify.sh state-check sh -c "python3 -I scripts/state-check.py && swift run --package-path ios/Tools/StateCheck state-check ."
	scripts/verify.sh saver-check python3 -I scripts/saver-check.py
	scripts/verify.sh boundary-check python3 -I scripts/boundary-check.py
	scripts/verify.sh file-split-check python3 -I scripts/file-split-check.py
	@scripts/verify.sh --summary

layout-report:
	@python3 -I scripts/file-split-check.py --report

verify-docs:
	scripts/verify.sh docs-check-test scripts/docs-check-test.py
	scripts/verify.sh docs-check scripts/docs-check.py --terms $(CLAUDE_CONFIG)/docs/config/development.md
	scripts/verify.sh json-format scripts/json-format.sh check
	scripts/verify.sh scenarios-check-test scripts/scenarios-check-test.py
	scripts/verify.sh scenarios-check scripts/scenarios-check.py
	@test -f $(CLAUDE_CONFIG)/dotclaude/hooks/docs-check.py || { echo "NG claude-config が無い: $(CLAUDE_CONFIG)"; exit 1; }
	scripts/verify.sh docs-rules python3 -I $(CLAUDE_CONFIG)/dotclaude/hooks/docs-check.py $$(git ls-files '*.md')

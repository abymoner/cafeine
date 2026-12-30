BUILD_DIR = .build/release
APP_NAME = cafeine.app
INSTALL_DIR = /Applications
IDENTIFIER = local.cafeine.app

.PHONY: all build install start stop clean icns

all: build

build:
	swift build -c release -Xswiftc -target -Xswiftc arm64-apple-macosx11.0

icns:
	python3 scripts/make_icon.py
	python3 scripts/build_icns.py

install: build icns
	rm -rf $(APP_NAME)
	mkdir -p $(APP_NAME)/Contents/MacOS $(APP_NAME)/Contents/Resources
	cp $(BUILD_DIR)/cafeine $(APP_NAME)/Contents/MacOS/
	chmod +x $(APP_NAME)/Contents/MacOS/cafeine
	cp .build/cafeine.icns $(APP_NAME)/Contents/Resources/cafeine.icns
	@printf '%s\n' \
		'<?xml version="1.0" encoding="UTF-8"?>' \
		'<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
		'<plist version="1.0">' \
		'<dict>' \
		'	<key>CFBundleDevelopmentRegion</key>' \
		'	<string>en</string>' \
		'	<key>CFBundleExecutable</key>' \
		'	<string>cafeine</string>' \
		'	<key>CFBundleIdentifier</key>' \
		'	<string>$(IDENTIFIER)</string>' \
		'	<key>CFBundleName</key>' \
		'	<string>cafeine</string>' \
		'	<key>CFBundleDisplayName</key>' \
		'	<string>cafeine</string>' \
		'	<key>CFBundleInfoVersionKey</key>' \
		'	<string>1.0</string>' \
		'	<key>CFBundlePackageType</key>' \
		'	<string>APPL</string>' \
		'	<key>CFBundleIconFile</key>' \
		'	<string>cafeine</string>' \
		'	<key>CFBundleShortVersionString</key>' \
		'	<string>1.0</string>' \
		'	<key>CFBundleVersion</key>' \
		'	<string>1</string>' \
		'	<key>LSMinimumSystemVersion</key>' \
		'	<string>11.0</string>' \
		'	<key>LSUIElement</key>' \
		'	<true/>' \
		'</dict>' \
		'</plist>' > $(APP_NAME)/Contents/Info.plist
	cp -R $(APP_NAME) $(INSTALL_DIR)/
	@echo "Installed to $(INSTALL_DIR)/$(APP_NAME)"

start:
	(caffeinate -dim >/dev/null 2>&1 &)

stop:
	pkill -x caffeinate || true

clean:
	rm -rf .build
	rm -rf $(APP_NAME)
	rm -rf $(INSTALL_DIR)/$(APP_NAME)

SRC = Sources/History.swift Sources/main.swift
APP = .build/Clipkeep.app

.PHONY: install run test lint
install:
	mkdir -p $(APP)/Contents/MacOS
	swiftc -O $(SRC) -o $(APP)/Contents/MacOS/Clipkeep
	printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleExecutable</key><string>Clipkeep</string><key>CFBundleIdentifier</key><string>com.clipkeep.app</string><key>CFBundleName</key><string>Clipkeep</string><key>CFBundlePackageType</key><string>APPL</string><key>LSUIElement</key><true/></dict></plist>' > $(APP)/Contents/Info.plist
	codesign --force --sign - $(APP)
run: install
	open $(APP)
test:
	mkdir -p .build && swiftc $(SRC) -Onone -o .build/selftest && .build/selftest --selftest
lint:
	swiftc -typecheck $(SRC)

APP := build/FFWM.app
CONTENTS := $(APP)/Contents
SWIFTC := xcrun swiftc -module-cache-path build/ModuleCache -target $(shell uname -m)-apple-macosx13.0

.PHONY: all test
all: $(CONTENTS)/_CodeSignature/CodeResources

$(CONTENTS)/_CodeSignature/CodeResources: Sources/main.swift Sources/Focus.swift Sources/Hover.swift Info.plist Makefile $(wildcard Resources/*.lproj/*.strings)
	mkdir -p "$(CONTENTS)/MacOS"
	$(SWIFTC) -O Sources/*.swift -o "$(CONTENTS)/MacOS/FFWM"
	mkdir -p "$(CONTENTS)/Resources"
	cp -R Resources/*.lproj "$(CONTENTS)/Resources/"
	cp Info.plist "$(CONTENTS)/Info.plist"
	codesign --force --sign - "$(APP)"

test:
	mkdir -p build
	$(SWIFTC) Sources/Hover.swift Tests/main.swift -o build/hover-tests
	build/hover-tests

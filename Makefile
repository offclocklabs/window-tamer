.PHONY: build app run debug clean

build:
	swift build

app:
	./scripts/build-app.sh release

run: app
	open dist/Workbench.app

debug:
	./scripts/build-app.sh debug
	./dist/Workbench.app/Contents/MacOS/Workbench

clean:
	rm -rf .build dist

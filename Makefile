.PHONY: build app run debug clean

build:
	swift build

app:
	./scripts/build-app.sh release

run: app
	open "dist/Window Tamer.app"

debug:
	./scripts/build-app.sh debug
	"./dist/Window Tamer.app/Contents/MacOS/WindowTamer"

clean:
	rm -rf .build dist

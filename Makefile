# Windows paths, seen from WSL
WIN_USERPROFILE ?= /mnt/c/Users/$(WIN_USER)
APPDATA      := $(WIN_USERPROFILE)/AppData/Roaming
STARTUP_DIR  := $(APPDATA)/Microsoft/Windows/Start Menu/Programs/Startup
SYS32        := /mnt/c/Windows/System32
AHK_DIR      := /mnt/c/Startup
ACCEL_SRC    := setup/windows/accel
SRC          := setup/windows/src
ASSETS       := setup/windows/assets

.PHONY: install clean push pull check-env check-admin ahk mpv wsl-config alacritty win-yank file2clip win

install:
	python3 ./installer.py -y

clean:
	rm -rf -- *.bin

# Usage: make push MSG=" my message"
push:
	chmod +x local/bin/*
	git add .
	git diff --cached --quiet || git commit -m "$$(date)$(MSG)"
	git push

pull:
	git pull

check-env:
	@test -d "$(APPDATA)" || { echo 'Not found: "$(APPDATA)". Set WIN_USER or WIN_USERPROFILE.'; exit 1; }

check-admin:
	@$(SYS32)/fltmc.exe >/dev/null 2>&1 || { echo 'Run Alacritty as administrator (after: wsl --shutdown).'; exit 1; }

# TODO: AHK slow down the mouse in drawing software, or on a key combination
ahk: check-env check-admin
	clang --target=x86_64-w64-windows-gnu -fdefer-ts -std=gnu2x -O3 $(SRC)/remaps.c -o $(SRC)/remaps.exe -mwindows -luser32
	# Ignore the error when remaps.exe isn't running
	$(SYS32)/taskkill.exe /F /IM remaps.exe >/dev/null 2>&1 || true
	mkdir -p "$(AHK_DIR)" "$(STARTUP_DIR)"
	cp -r $(SRC)/ahk/. "$(AHK_DIR)/"
	cp $(SRC)/keyboard-rate.ps1 $(SRC)/remaps.exe "$(AHK_DIR)/"
	cp -r $(ACCEL_SRC) "$(AHK_DIR)/"
	cp setup/windows/startup.bat "$(STARTUP_DIR)/startup.bat"
	cd /mnt/c && $(SYS32)/cmd.exe /c start "" "$$(wslpath -w "$(STARTUP_DIR)/startup.bat")"

# Replaces the whole mpv config folder on Windows
mpv: check-env
	rm -rf "$(APPDATA)/mpv"
	cp -r config/mpv "$(APPDATA)/mpv"

# Replaces the whole alacritty config folder on Windows
alacritty: check-env
	rm -rf "$(APPDATA)/alacritty"
	cp -r config/alacritty "$(APPDATA)/alacritty"

wsl-config: check-env
	sudo cp config/wsl.conf /etc/wsl.conf
	cp setup/windows/.wslconfig "$(WIN_USERPROFILE)/.wslconfig"
	@echo 'Run "wsl --shutdown" from Windows to apply.'


# Installed in Linux, so no admin is needed

win-yank:
	mkdir -p "$(HOME)/.local/bin"
	install -m 755 $(ASSETS)/win32yank.exe "$(HOME)/.local/bin/win32yank.exe"

file2clip:
	mkdir -p "$(HOME)/.local/bin"
	install -m 755 $(ASSETS)/file2clip.exe "$(HOME)/.local/bin/file2clip.exe"

win: ahk wsl-config win-yank file2clip alacritty mpv

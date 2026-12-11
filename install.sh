#!/bin/bash
set -e


# root check
if [ $(id -u) -eq 0 ]
  then echo "Please do not run this script as root, try again without sudo."
  exit
fi

echo "Plasma Mobile - Steam Environment Installer"
echo "------"
echo "This is only intended to be installed on the AYN Thor, and was tested on pocknix."
echo "Do not install this on any other device"
echo "You will be asked for your sudo password, be prepared for that."
echo "Your device will restart after the script is installed. Be sure to save any work you have open."
echo "You need to be in plasma-mobile for the autostart to work."
read -n 1 -s -r -p "Press any key to continue, or CTRL+C to quit"
echo

if [ "$1" == "--local" ]; then
	LOCAL_INSTALL=true
else
	LOCAL_INSTALL=false
fi
		
plusx_loop () {
	DIR=$1
	LIST=$(ls $DIR)
	for file in $LIST; do {
		chmod +x "$DIR/$file"
	}
	done
}

# the default capability map for the AYN Button has it set to quickaccess instead of quickaccess2.
# this change is permanant, but shouldn't effect base user experience.

SUDOERS_FILES=$(ls $SUDOERS_DIR)

BASE_URL="https://raw.githubusercontent.com/winghugs/thor-gamescope-kde/refs/heads/main"

FILE_MAPPINGS=(
  "config/inputplumber/profiles/default.yaml|$HOME/.config/inputplumber/profiles/default.yaml"
  "config/plasma-gamescope-thor/blackout.qml|$HOME/.config/plasma-gamescope-thor/blackout.qml"
  "config/systemd/user/steam-gamescope-plasma.service|$HOME/.config/systemd/user/steam-gamescope-plasma.service"
  "etc/inputplumber/capability_maps.d/thor-gamepad.yaml|/etc/inputplumber/capability_maps.d/thor-gamepad.yaml"
  "etc/sudoers.d/11-ds-backlight|/etc/sudoers.d/11-ds-backlight"
  "etc/sudoers.d/12-steam-shutdown-replacement|/etc/sudoers.d/12-steam-shutdown-replacement"
  "etc/sudoers.d/13-inputplumber-restart|/etc/sudoers.d/13-inputplumber-restart"
  "local/bin/azahar_ds|$HOME/.local/bin/azahar_ds"
  "local/bin/cemu_ds|$HOME/.local/bin/cemu_ds"
  "local/bin/melonds_ds|$HOME/.local/bin/melonds_ds"
  "local/bin/start-gamescope-plasma|$HOME/.local/bin/start-gamescope-plasma"
  "local/bin/steam-shutdown|$HOME/.local/bin/steam-shutdown"
  "local/bin/thor-blackout-bottom|$HOME/.local/bin/thor-blackout-bottom"
  "local/bin/thor-brightness-adjust|$HOME/.local/bin/thor-brightness-adjust"
  "local/share/applications/steam-gamescope-plasma.desktop|$HOME/.local/share/applications/steam-gamescope-plasma.desktop"
  "local/share/applications/thor-blackout-bot.desktop|$HOME/.local/share/applications/thor-blackout-bot.desktop"
  "local/share/applications/thor-bot-brightness.desktop|$HOME/.local/share/applications/thor-bot-brightness.desktop"
)

for file in "${FILE_MAPPINGS[@]}"; do
	src="${file%%|*}"
	dst="${file##*|}"
	url="$BASE_URL/$src"
	dir="$(dirname "${dst}")"

# etc stuff needs root
	if [[ "$dst" == *etc* ]]; then {
		if [ ! -d "$dir" ]; then
			sudo mkdir -p "$dir"
		fi
		curl -fsSL "$url" | sudo tee "$dst"
	}
	else
		if [ ! -d "$dir" ]; then
			mkdir -p "$dir"
		fi
    	curl -fsSL "$url" > "$dst"
	fi
done

# no more root needed
plusx_loop "$HOME/.local/bin/"

# rule creation
ORDER=""
newrule_start () {
    RULE_ID=$(uuidgen)
    count=$(kreadconfig6 --file kwinrulesrc --group General --key count --default 0 | sed 's/\“//' | sed 's/\”//')
    if [[ -z "$count" ]]; then
        count="0"
    fi
    new_count=$((count + 1))
    kwriteconfig6 --file kwinrulesrc --group General --key count "$new_count"
}

newrule_end () {
    if [[ $new_count -ne 1 ]]; then {
        ORDER+=","
        ORDER+="$RULE_ID"
    }
    else {
        ORDER="$RULE_ID"
    }
    fi
    kwriteconfig6 --file kwinrulesrc --group General --key rules "$ORDER"
}

newrule_start
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "Blackout Rule"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreen "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screen "1"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key title "bottom-screen-blackout-thor"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key titlematch "2"
newrule_end

newrule_start
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "melonDS1"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key above "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key aboverule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key maximizehoriz "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key maximizehorizrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key maximizevert "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key maximizevertrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layer "fullscreen"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layerrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screen "0"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key title "\\[w1\\]"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key titlematch "3"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclass "melonDS net.kuribo64.melonDS"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclasscomplete "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclassmatch "1"
newrule_end

newrule_start
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "melonDS2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key aboverule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key maximizehoriz "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key maximizehorizrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key maximizevert "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key maximizevertrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layer "fullscreen"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layerrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screen "1"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key title "\\[w2\\]"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key titlematch "3"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclass "melonDS net.kuribo64.melonDS"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclassmatch "1"
newrule_end

newrule_start
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "AzaharBottom"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key above "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key aboverule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key decorationpolicy "none"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key decorationpolicyrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreen "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layer "fullscreen"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layerrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screen "1"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key title "Secondary Window"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key titlematch "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key types "1"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclass "Azahar"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclassmatch "1"
newrule_end

newrule_start
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "AzaharTop"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key above "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key aboverule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key decorationpolicy "none"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key decorationpolicyrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreen "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layer "fullscreen"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layerrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screen "0"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key types "1"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclass "Azahar"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclassmatch "1"
newrule_end

newrule_start
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "Cemu1"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key above "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key aboverule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key decorationpolicy "server"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key decorationpolicyrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreen "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layer "fullscreen"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layerrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screen "0"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key title "Cemu"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key titlematch "3"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclass "info.cemu.Cemu"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclassmatch "1"
newrule_end

newrule_start
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "Cemu2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key above "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key aboverule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key decorationpolicy "server"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key decorationpolicyrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layer "fullscreen"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key layerrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreen "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screen "1"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key title "GamePad View"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key titlematch "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclass "info.cemu.Cemu"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclassmatch "1"
newrule_end

newrule_start
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "GamescopeTopExplicit"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreen "true"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key fullscreenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screen "0"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclass "gamescope"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclassmatch "1"
newrule_end

qdbus6 org.kde.KWin /KWin reconfigure

echo
echo
echo
echo
echo "All done! Rebooting in 5..."
sleep 1
echo "4..."
sleep 1
echo "3..."
sleep 1
echo "2..."
sleep 1
echo "1..."
sleep 1
systemctl reboot

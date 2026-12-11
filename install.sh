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
		

CURRENT_DIR=$(pwd)
CONFIG_DIR="$HOME/.config/gamescope-plasma-thor/"
INPL_DIR="$HOME/inputplumber/"
INSTALL_DIR="$CONFIG_DIR/tmp/install/thor-gamescope-kde-main"
SUDOERS_DIR="$INSTALL_DIR/etc/sudoers.d"
SUDOERS_SYSTEM="/etc/sudoers.d/"

# folder init
if [ ! -d "$CONFIG_DIR" ] || [ ! -d "$CONFIG_DIR/tmp/install/" ]; then
		mkdir -p "$CONFIG_DIR/tmp/install"
fi

if [ ! -d "$INPL_DIR/profiles/" ]; then
		mkdir -p "$INPL_DIR/profiles/"
fi

if [ ! -d "$HOME/.local/bin/" ]; then
		mkdir -p "$HOME/.local/bin/"
fi

if [ ! -d "$HOME/.local/share/applications" ]; then
		mkdir -p "$HOME/.local/share/applications/"
fi

if [ ! -d "$HOME/.config/systemd/" ] || [ ! -d "$HOME/.config/systemd/user/" ]; then
		mkdir -p "$HOME/.config/systemd/user"
fi

if [ ! -d "$HOME/.config/inputplumber/" ] || [ ! -d "$HOME/.config/inputplumber/profiles/" ]; then
		mkdir -p "$HOME/.config/inputplumber/profiles/"
fi

copy_loop () {
	DIR=$1
	DEST=$2
	LIST=$(ls $DIR)
	for file in $LIST; do {
		if [ -f "$DEST/$file" ]; then
				rm "$DEST/$file"
		fi
		cp "$DIR/$file" "$DEST/$file" -r
	}
	done
}

plusx_loop () {
	DIR=$1
	LIST=$(ls $DIR)
	for file in $LIST; do {
		chmod +x "$DIR/$file"
	}
	done
}

# download source if local
if [ $LOCAL_INSTALL ]; then {
	if [ ! -d "$INSTALL_DIR" ]; then
			mkdir $INSTALL_DIR
	fi
	copy_loop "$CURRENT_DIR" "$INSTALL_DIR"
}
else {
	cd "$CONFIG_DIR/tmp/install/"
	curl -L "https://github.com/winghugs/thor-gamescope-kde/archive/refs/heads/master.zip" -o "./install.zip"
	unzip "install.zip" -d .
	rm "$CONFIG_DIR/tmp/install/install.zip"
}
fi


# everything that needs root
SUDOERS_FILES=$(ls $SUDOERS_DIR)

for file in $SUDOERS_FILES; do {
		sudo cp "$SUDOERS_DIR/$file" "$SUDOERS_SYSTEM/$file"
		sudo chmod 0440 "$SUDOERS_SYSTEM/$file"
}
done

# the default capability map for the AYN Button has it set to quickaccess instead of quickaccess2.
# this change is permanant, but shouldn't effect base user experience.
sudo mkdir -p "/etc/inputplumber/capability_maps.d/"
sudo cp "$INSTALL_DIR/etc/inputplumber/capability_maps.d/"* "/etc/inputplumber/capability_maps.d/"



# no more root needed
plusx_loop "$INSTALL_DIR/local/bin/"
copy_loop "$INSTALL_DIR/local/bin" "$HOME/.local/bin"
copy_loop "$INSTALL_DIR/local/share/applications" "$HOME/.local/share/applications"
copy_loop "$INSTALL_DIR/config/inputplumber/profiles/" "$HOME/.config/inputplumber/profiles/"
copy_loop "$INSTALL_DIR/config/gamescope-plasma-thor/" "$HOME/.config/gamescope-plasma-thor/"
copy_loop "$INSTALL_DIR/config/systemd/user/" "$HOME/.config/systemd/user/"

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

newrule_start
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "BottomScreenLock"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screen "1" 
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key screenrule "2"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key types "1"
newrule_end

qdbus6 org.kde.KWin /KWin reconfigure

cd "$CURRENT_DIR"
rm -r "$CONFIG_DIR/tmp/install"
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

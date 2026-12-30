#!/bin/sh
WEBSERVER_BASE="/mini_local/www_pax/apk"
APK="apk.static" #binary for apk, loaded toolchain has it as apk.static

#directory with all source packages
NEW_PKGS="$HOME/pax-s920/homebrew/"

echo "Syncing packages from $NEW_PKGS"

#create a temp folder for the checked packages
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT HUP INT TERM

if [ -f "$WEBSERVER_BASE/armel/Packages.adb" ]; then
	cd $WEBSERVER_BASE
	TMP_HASHES=$("$APK" adbdump "$WEBSERVER_BASE/armel/Packages.adb" 2>/dev/null)
else
	cd $WEBSERVER_BASE
	sh sign_create_repo.sh
fi

HASHES=$(echo "$TMP_HASHES" | sed -n 's/^[[:space:]]*hashes:[[:space:]]*//p')

#start iterating over the ``new packages``
find "$NEW_PKGS" -type f -name '*.apk' |
while IFS= read -r pkg; do
	filename=$(basename "$pkg")
	dest="armel/$filename"

	printf "Checking $filename"
	#create temp package to get the hash
	"$APK" --allow-untrusted mkndx --hash sha256 --output "$TMP/package.adb" "$pkg" >/dev/null
	nonsigned_dump_output=$("$APK" adbdump "$TMP/package.adb" 2>/dev/null)
	hash=$(echo "$nonsigned_dump_output" | sed -n 's/^[[:space:]]*hashes:[[:space:]]*//p')

	#echo "Hash: $hash"
	#compare hash against existing packages
	if [[ "$HASHES" == *"$hash"* ]]; then
		echo ", skipping..."
		continue
	fi

	echo ", copying to the repo..."
	cp $pkg "$WEBSERVER_BASE/$dest"
done

_sign() {
	cd $WEBSERVER_BASE
	sh sign_create_repo.sh
}

_archive_pass() {
	cd $WEBSERVER_BASE
	sh archive_old_packages.sh
}

_sign #so that it updates the package lists
_archive_pass #so it dedups
_sign >/dev/null #annoying second pass, so that it removes the duplicates

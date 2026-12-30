WEBSERVER_BASE="/mini_local/www_pax/apk"
PKG_FOLDER=${PKG_FOLDER:-"$WEBSERVER_BASE/armel"}
cd $WEBSERVER_BASE

APK="apk.static" #binary for apk, loaded toolchain has it as apk.static
KEY="$WEBSERVER_BASE/apkomat.pem"

#we won't have any other architecture anyway (unless we start doing armv7 PAXes?)
cd $PKG_FOLDER

echo "##########"
echo "Repo pass for $PKG_FOLDER"

for pkg in ./*.apk; do
	[ -f "$pkg" ] || continue

	if "$APK" --keys-dir "$WEBSERVER_BASE" verify "$pkg" >/dev/null 2>&1; then
		#echo "Skipping $pkg (already verified)"
		continue
	fi

	echo "Signing $pkg"
	"$APK" --allow-untrusted --sign-key "$KEY" adbsign --reset-signatures "$pkg"

	echo "Verifying..."
	"$APK" --keys-dir "$WEBSERVER_BASE" verify "$pkg" || exit 1
done

if [ -f "Packages.adb" ]; then
	echo "Updating package database"
	"$APK" --keys-dir "$WEBSERVER_BASE" --sign-key "$KEY" mkndx --index Packages.adb  --output Packages.adb ./*.apk
else
	echo "Creating package database"
	"$APK" --keys-dir "$WEBSERVER_BASE" --sign-key "$KEY" mkndx --output Packages.adb ./*.apk
fi

echo "Verifying database..."
"$APK" --keys-dir "$WEBSERVER_BASE" verify Packages.adb

echo "Generating Packages.json for apkbrowser"
rm Packages.json
"$APK" adbdump --format=json Packages.adb > Packages.json

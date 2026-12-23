#!/bin/sh
WEBSERVER_BASE="/mini_local/www_pax/apk"
APK="apk.static" #binary for apk, loaded toolchain has it as apk.static

RAW_DUPLICATES=$(jq -r '
	.packages
	| group_by(.name)
	| .[]
	| select(length > 1)
	| .[]
	| [.name, "\(.name)-\(.version).apk"]
	| @tsv
' $WEBSERVER_BASE/armel/Packages.json)

#hack
TAB=$(printf '\t')

DUPLICATES=$(printf '%s\n' "$RAW_DUPLICATES" |
while IFS="$TAB" read -r name filename; do
	file="$WEBSERVER_BASE/armel/$filename"
	printf '%s\t%s\t%s\n' "$name" "$(stat -c '%Y' "$file")" "$filename"
done)

#pre-sort based on the names and dates
printf '%s\n' "$DUPLICATES" | sort -t "$TAB" -k1,1 -k2,2nr |
while IFS="$TAB" read -r name timestamp filename; do
	if [ "$name" = "$previous_name" ]; then
		mv "$WEBSERVER_BASE/armel/$filename" $WEBSERVER_BASE/archive/armel/

	#else	we don't have to mention that we are keeping the newer ones
	#	printf 'keep %s  %s\n' "$timestamp" "$filename"
	fi

	previous_name=$name
done

_sign() {
	cd $WEBSERVER_BASE
	PKG_FOLDER="$WEBSERVER_BASE/archive/armel" sh sign_create_repo.sh
}

_sign

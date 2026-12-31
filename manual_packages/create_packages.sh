. $PAXPATH/homebrew/build_helper.sh

var_cleanup() {

######################################################
# PLEASE MAKE SURE THE UNUSED PKG VARS ARE CLEARED mannnnn
unset "${!PKG_@}"
######################################################

}


java() {

PKG_NAME="oracle-jre8"
PKG_DESC="Oracle Java Runtime Environment 8"
PKG_VER="1.8.0_p6"
PKG_AUTHOR="Oracle Corporation"
PKG_PROVIDES="java8-jre"
PKG_PROVIDES_PRIORITY="1"

_packaging() {
	mkdir -p "$PKG_APPS_DIR/Java/"
	cp -RP "jre1.8.0_06_pax" "$PKG_APPS_DIR/Java/jre-1.8/"

	#patching to include out lib folders as well
	for f in "$PKG_APPS_DIR/Java/jre-1.8/bin"/*; do
		patchelf --set-rpath '$ORIGIN/../lib/arm/jli:$ORIGIN/../lib/arm:/data/app/MAINAPP/lib:/mnt/sdcard/lib' "$f"
	done

	for f in "$PKG_APPS_DIR/Java/jre-1.8/lib/arm"/*; do
		patchelf --set-rpath '$ORIGIN:$ORIGIN/jli:$ORIGIN/..:/data/app/MAINAPP/lib:/mnt/sdcard/lib' "$f"
	done

	for f in "$PKG_APPS_DIR/Java/jre-1.8/lib/arm/jli"/*; do
		patchelf --set-rpath '$ORIGIN:$ORIGIN/jli:$ORIGIN/..:/data/app/MAINAPP/lib:/mnt/sdcard/lib' "$f"
	done
}

build_header

package_init

packaging

package_create

#debug
find ./pkg_output

mv *.apk ../armel/

build_clean

}

paxman_roms() {

PKG_NAME="PAXMAN-roms"
PKG_DESC="Necessary ROMs for PAXMAN"
PKG_VER="1.0"
PKG_AUTHOR="Namco"
PKG_PROVIDES=""
PKG_PROVIDES_PRIORITY=""

_packaging() {
        mkdir -p "$PKG_APPS_DIR/PAXMAN/"
        cp -RP "paxman_roms/" "$PKG_APPS_DIR/PAXMAN/pacman/"
}

build_header

package_init

packaging

package_create

#debug
find ./pkg_output

mv *.apk ../armel/

build_clean

}

kexec_module() {

PKG_NAME="kexec-module"
PKG_DESC="Required kernel counterpart for Kexec"
PKG_VER="1.1"
PKG_AUTHOR="amonakov (Alexander Monakov) & Morc @ 370network"

_packaging() {
        cp -RP "kexec-mod.ko_" "$PKG_LIB_DIR/kexec-mod.ko"
        cp -RP "kexec-redir.so_" "$PKG_LIB_DIR/kexec-redir.so"
}

build_header

package_init

packaging

package_create

#debug
find ./pkg_output

mv *.apk ../armel/

build_clean

}

#java
#var_cleanup
#paxman_roms
var_cleanup
kexec_module


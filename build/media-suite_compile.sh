#!/bin/bash
# shellcheck disable=SC1090,SC1091,SC2119,SC2191,SC2086,SC2016
shopt -s extglob

if [[ -z $LOCALBUILDDIR ]]; then
    printf '%s\n' \
        "Something went wrong." \
        "MSYSTEM: $MSYSTEM" \
        "pwd: $(cygpath -w "$(pwd)")" \
        "fstab: " \
        "$(cat /etc/fstab)" \
        "Create a new issue and upload all logs you can find, especially compile.log"
    read -r -p "Enter to continue" ret
    exit 1
fi
FFMPEG_BASE_OPTS=("--pkg-config=pkgconf" --pkg-config-flags="--keep-system-libs --keep-system-cflags --static" "--cc=$CC" "--cxx=$CXX" "--ld=$CXX" "--extra-cxxflags=-fpermissive" "--extra-cflags=-Wno-int-conversion")
printf '\nBuild start: %(%F %T %z)T\n' -1 >> "$LOCALBUILDDIR/newchangelog"

printf '#!/bin/bash\nbash %s %s\n' "$LOCALBUILDDIR/media-suite_compile.sh" "$*" > "$LOCALBUILDDIR/last_run"

suiteMode=no

while true; do
    case $1 in
    --cpuCount=* ) cpuCount=${1#*=} && shift ;;
    --mp4box=* ) mp4box=${1#*=} && shift ;;
    --rtmpdump=* ) rtmpdump=${1#*=} && shift ;;
    --vpx=* ) vpx=${1#*=} && shift ;;
    --x264=* ) x264=${1#*=} && shift ;;
    --x265=* ) x265=${1#*=} && shift ;;
    --other265=* ) other265=${1#*=} && shift ;;
    --flac=* ) flac=${1#*=} && shift ;;
    --fdkaac=* ) fdkaac=${1#*=} && shift ;;
    --mediainfo=* ) mediainfo=${1#*=} && shift ;;
    --sox=* ) sox=${1#*=} && shift ;;
    --ffmpeg=* ) ffmpeg=${1#*=} && shift ;;
    --ffmpegUpdate=* ) ffmpegUpdate=${1#*=} && shift ;;
    --ffmpegPath=* ) ffmpegPath="${1#*=}"; shift ;;
    --ffmpegChoice=* ) ffmpegChoice=${1#*=} && shift ;;
    --ffmpegKeepLegacyOpts=* ) ffmpegKeepLegacyOpts=${1#*=} && shift ;;
    --openh264=* ) openh264=${1#*=} && shift ;;
    --mpv=* ) mpv=${1#*=} && shift ;;
    --libmpv=* ) libmpv=${1#*=} && shift ;;
    --deleteSource=* ) deleteSource=${1#*=} && shift ;;
    --license=* ) license=${1#*=} && shift ;;
    --standalone=* ) standalone=${1#*=} && shift ;;
    --suite=* ) suiteMode=${1#*=} && shift ;;
    --stripping* ) stripping=${1#*=} && shift ;;
    --packing* ) packing=${1#*=} && shift ;;
    --logging=* ) logging=${1#*=} && shift ;;
    --bmx=* ) bmx=${1#*=} && shift ;;
    --aom=* ) aom=${1#*=} && shift ;;
    --faac=* ) faac=${1#*=} && shift ;;
    --exhale=* ) exhale=${1#*=} && shift ;;
    --curl=* ) curl=${1#*=} && shift ;;
    --cyanrip=* ) cyanrip=${1#*=} && shift ;;
    --ripgrep=* ) ripgrep=${1#*=} && shift ;;
    --rav1e=* ) rav1e=${1#*=} && shift ;;
    --dav1d=* ) dav1d=${1#*=} && shift ;;
    --libavif=* ) libavif=${1#*=} && shift ;;
    --libheif=* ) libheif=${1#*=} && shift ;;
    --jpegxl=* ) jpegxl=${1#*=} && shift ;;
    --jpegli=* ) jpegli=${1#*=} && shift ;;
    --av1an=* ) av1an=${1#*=} && shift ;;
    --uvg266=* ) uvg266=${1#*=} && shift ;;
    --vvenc=* ) vvenc=${1#*=} && shift ;;
    --vvdec=* ) vvdec=${1#*=} && shift ;;
    --jq=* ) jq=${1#*=} && shift ;;
    --jo=* ) jo=${1#*=} && shift ;;
    --dssim=* ) dssim=${1#*=} && shift ;;
    --gifski=* ) gifski=${1#*=} && shift ;;
    --avs2=* ) avs2=${1#*=} && shift ;;
    --dovitool=* ) dovitool=${1#*=} && shift ;;
    --hdr10plustool=* ) hdr10plustool=${1#*=} && shift ;;
    --timeStamp=* ) timeStamp=${1#*=} && shift ;;
    --noMintty=* ) noMintty=${1#*=} && shift ;;
    --ccache=* ) ccache=${1#*=} && shift ;;
    --svthevc=* ) svthevc=${1#*=} && shift ;;
    --svtav1=* ) svtav1=${1#*=} && shift ;;
    --svtvp9=* ) svtvp9=${1#*=} && shift ;;
    --xvc=* ) xvc=${1#*=} && shift ;;
    --vlc=* ) vlc=${1#*=} && shift ;;
    --zlib=* ) zlib=${1#*=} && shift ;;
    --exitearly=* ) exitearly=${1#*=} && shift ;;
    # --autouploadlogs=* ) autouploadlogs=${1#*=} && shift ;;
    -- ) shift && break ;;
    -* ) echo "Error, unknown option: '$1'." && exit 1 ;;
    * ) break ;;
    esac
done

[[ $ccache != y ]] && export CCACHE_DISABLE=1

# shellcheck source=media-suite_deps.sh
source "$LOCALBUILDDIR"/media-suite_deps.sh
if [[ -f "$LOCALBUILDDIR"/media-suite_deps_extra.sh ]]; then
    source "$LOCALBUILDDIR"/media-suite_deps_extra.sh
fi

# shellcheck source=media-suite_helper.sh
source "$LOCALBUILDDIR"/media-suite_helper.sh

if [[ $exitearly = EE1 ]]; then
    do_simple_print -p '\n\t'"${orange}Exit due to env var MABS_EXIT_EARLY set to EE1"
    exit 0
fi

do_simple_print -p "${orange}Warning: We will not accept any issues lacking any form of logs or logs.zip!$reset"

cd_safe "$LOCALBUILDDIR"
source /local64/etc/profile2.local

set_title
do_simple_print -p '\n\t'"${orange}Starting $bits compilation of all tools$reset"
[[ -f $HOME/custom_build_options ]] &&
    echo "Imported custom build options (unsupported)" &&
    source "$HOME"/custom_build_options

cd_safe "$LOCALBUILDDIR"

do_getFFmpegConfig "$license"
declare -A MPV_OPTS
eval "MPV_OPTS=($(do_getMpvConfig))"

do_fix_pkgconfig_abspaths

# In case a build was interrupted before reversing hide_conflicting_libs
[[ -d $LOCALDESTDIR/opt/cyanffmpeg ]] &&
    hide_conflicting_libs -R "$LOCALDESTDIR/opt/cyanffmpeg"
hide_conflicting_libs -R
do_hide_all_sharedlibs
create_ab_pkgconfig
create_cmake_toolchain
create_ab_ccache

set_title "compiling global tools"
do_simple_print -p '\n\t'"${orange}Starting $bits compilation of global tools${reset}"

rust_wanted=false
if [[ "$ripgrep|$rav1e|$dssim|$libavif|$dovitool|$hdr10plustool|$av1an" = *y* ]] ||
    [[ $gifski != n ]] || [[ $zlib = rs ]] || enabled_any librav1e librsvg; then
    rust_wanted=true
fi

[[ $packing = y ]] && do_pacman_install upx

if $rust_wanted; then
    do_pacman_install rust
    [[ $CC =~ clang ]] && rust_target_suffix="llvm"
fi

if [[ $libavif = y ]] || [[ $dovitool = y ]] || [[ $zlib = rs ]] || enabled_any librav1e librsvg; then
    do_pacman_install cargo-c
fi

_check=(libz.a zlib.pc)
_zlib_uninstall=(lib/cmake/{zlib,minizip} z{conf,lib,lib_name_mangling}.h chromeconf.h include/minizip libzs.a libminizip.{,l,s}a minizip.pc)
if [[ $zlib = n ]]; then
    # uninstall existing zlib files, if the user switched from building zlib to using the msys2 package
    do_uninstall "${_check[@]}" "${_zlib_uninstall[@]}"
    zlib_dir="$MINGW_PREFIX"
else
    zlib_dir="$LOCALDESTDIR"
    if [[ $zlib = y ]]; then
        [[ $standalone = y ]] && _check+=(bin-global/mini{,un}zip.exe)
        if do_vcs "$SOURCE_REPO_ZLIB"; then
            zlib_patches=https://raw.githubusercontent.com/msys2/MINGW-packages/master/mingw-w64-zlib
            do_patch "$zlib_patches/01-no-extra-suffix-for-static-library.patch"
            extracommands=()
            if [[ $standalone = y ]]; then
                do_pacman_install bzip2
                do_patch "$zlib_patches/08-Add-bzip2-library-to-pkg-config-file.patch"
                sed -Ei 's/(OUTPUT_NAME mini(un)?zip)static\)/\1)/' contrib/minizip/CMakeLists.txt
                extracommands=(global -DZLIB_BUILD_MINIZIP=ON -DMINIZIP_ENABLE_BZIP2=ON)
            fi
            do_uninstall "${_check[@]}" "${_zlib_uninstall[@]}"
            do_cmakeinstall "${extracommands[@]}" -DZLIB_BUILD_{TESTING,SHARED}=OFF
            do_checkIfExist
            unset zlib_patches extracommands
        fi
    elif [[ $zlib = chromium ]]; then
        [[ $standalone = y ]] && _check+=(bin-global/mini{,g}zip.exe)
        if do_vcs "$SOURCE_REPO_ZLIBCHROMIUM"; then
            do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/zlib-chromium/0001-CMake-fix-standalone-static-builds-on-MinGW.patch"
            do_uninstall "${_check[@]}" "${_zlib_uninstall[@]}"
            extracommands=()
            [[ $standalone = y ]] && extracommands=(-DBUILD_MINIZIP_BIN=YES -DBUILD_MINIGZIP=YES)
            do_cmakeinstall -DZLIB_BUILD_SHARED=OFF -DZLIB_BUILD_STATIC=ON \
                -DUSE_ZLIB_RABIN_KARP_HASH=ON -DENABLE_SIMD_OPTIMIZATIONS=ON "${extracommands[@]}"
            [[ $standalone = y ]] && do_install minizip_bin.exe bin-global/minizip.exe &&
                do_install minigzip_bin.exe bin-global/minigzip.exe
            do_checkIfExist
            unset extracommands
        fi
    elif [[ $zlib = ng ]]; then
        [[ $standalone = y ]] && _check+=(bin-global/mini{,g}zip.exe)
        if do_vcs "$SOURCE_REPO_ZLIBNG"; then
            do_uninstall "${_check[@]}" "${_zlib_uninstall[@]}"
            do_cmakeinstall global -DZLIB_COMPAT=ON -DBUILD_TESTING=OFF
            if [[ $standalone = y ]] &&
                do_vcs "$SOURCE_REPO_MINIZIPNG"; then
                do_cmake_targets_error_to_warning zstd
                do_cmakeinstall global -DMZ_BUILD_TESTS=ON -DMZ_OPENSSL=OFF
            fi
            do_checkIfExist
        fi
    elif [[ $zlib = rs ]]; then
        if do_vcs "$SOURCE_REPO_ZLIBRS"; then
            cd_safe libz-rs-sys-cdylib
            # edit package metadata and library name to match zlib
            sed -e 's;libz_rs;libz;' -e 's;z_rs;z;' \
                -e '/^\[package\.metadata\.capi\.header\]$/a subdirectory = ""' -i Cargo.toml
            # gzprintf and gzvprintf require the upstream gzprintf feature and nightly Rust.
            # Upstream declares gzopen_w in zlib.h but has yet to implement it on Windows.
            PKG_CONFIG="$LOCALDESTDIR/bin/ab-pkg-config-static.bat" \
                log "rust.capi" cargo capi build \
                --release --jobs "$cpuCount" --prefix="$LOCALDESTDIR" -F gz
            zlib_rs_output="target/$CARCH-pc-windows-gnu$rust_target_suffix/release"
            zlib_rs_include=../libz-rs-sys/include
            do_uninstall "${_check[@]}" "${_zlib_uninstall[@]}"
            do_install "$zlib_rs_output/libz.a" libz.a
            do_install "$zlib_rs_output/libz.pc" zlib.pc
            do_install "$zlib_rs_include/zlib.h" zlib.h
            do_install "$zlib_rs_include/zconf.h" zconf.h
            do_checkIfExist
            unset zlib_rs_output zlib_rs_include
        fi
    fi
fi
unset _zlib_uninstall

# libpng is shared by libaribb24, leptonica/tesseract, libwebp tools,
# JPEG XL/JPEGli tools, libavif apps, and libheif tools. Keep it unconditional
# instead of duplicating this growing dependency condition at each consumer.
_deps=("$zlib_dir"/lib/libz.a)
_check=(libpng.{pc,{,l}a} libpng16.{pc,{,l}a} libpng16/png.h)
[[ $standalone = y ]] && _check+=(bin/pngfix.exe bin/png-fix-itxt.exe)
if do_vcs "$SOURCE_REPO_LIBPNG"; then
    do_uninstall include/libpng16 "${_check[@]}"
    do_autoupdate
    extracommands=()
    [[ $standalone = y ]] || extracommands+=(--disable-tools)
    do_separate_confmakeinstall --with-pic "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi

_check=(bin-global/rg.exe)
if [[ $ripgrep = y ]] &&
    do_vcs "$SOURCE_REPO_RIPGREP"; then
    do_uninstall "${_check[@]}"
    do_rust
    do_install "target/$CARCH-pc-windows-gnu$rust_target_suffix/release/rg.exe" bin-global/
    do_checkIfExist
fi

_check=(bin-global/jo.exe)
if [[ $jo = y ]] &&
    do_vcs "$SOURCE_REPO_JO"; then
    do_mesoninstall global
    do_checkIfExist
fi

_deps=("$MINGW_PREFIX"/lib/pkgconfig/oniguruma.pc)
_check=(bin-global/jq.exe)
if [[ $jq = y ]] &&
    do_vcs "$SOURCE_REPO_JQ"; then
    do_pacman_install -m bison flex
    do_pacman_install oniguruma
    do_uninstall "${_check[@]}"
    do_autoreconf
    CFLAGS+=' -D_POSIX_C_SOURCE' YFLAGS='--warnings=no-yacc' \
        do_separate_conf global --enable-{all-static,pthread-tls,maintainer-mode} --disable-docs
    do_make && do_install jq.exe bin-global/
    do_checkIfExist
fi

_check=(bin-global/dssim.exe)
if [[ $dssim = y ]] &&
    do_vcs "$SOURCE_REPO_DSSIM"; then
    do_uninstall "${_check[@]}"
    CFLAGS+=" -fno-PIC" do_rust
    do_install "target/$CARCH-pc-windows-gnu$rust_target_suffix/release/dssim.exe" bin-global/
    do_checkIfExist
fi

if [[ $gifski != n ]]; then
    if [[ $gifski = video ]]; then
        _check=("$LOCALDESTDIR"/opt/gifskiffmpeg/lib/pkgconfig/lib{av{codec,device,filter,format,util},swscale}.pc)
        if flavor=gifski do_vcs "https://code.ffmpeg.org/FFmpeg/FFmpeg.git#branch=release/8.0"; then
            do_uninstall "$LOCALDESTDIR"/opt/gifskiffmpeg
            [[ -f config.mak ]] && log "distclean" make distclean
            create_build_dir gifski
            mapfile -t audio_codecs < <(
                sed -n '/audio codecs/,/external libraries/p' ../libavcodec/allcodecs.c |
                sed -n 's/^[^#]*extern.* *ff_\([^ ]*\)_decoder;/\1/p')
            mapfile -t image_demuxers < <(
                sed -n '/image demuxers/,/external libraries/p' ../libavformat/allformats.c |
                sed -n 's/^[^#]*extern.* *ff_\([^ ]*\)_demuxer;/\1/p')
            config_path=.. do_configure "${FFMPEG_BASE_OPTS[@]}" \
                --prefix="$LOCALDESTDIR/opt/gifskiffmpeg" \
                --enable-static --disable-shared --disable-programs \
                --disable-autodetect --disable-everything \
                --disable-{debug,doc,network,protocols} \
                --enable-{decoders,demuxers} \
                --enable-filter=format,fps,scale --enable-protocol=file \
                --disable-bsf=evc_frame_merge,media100_to_mjpegb,vp9_superframe_split \
                --disable-decoder="$(IFS=, ; echo "${audio_codecs[*]}")" \
                --disable-demuxer="$(IFS=, ; echo "${image_demuxers[*]}"),image2pipe,yuv4mpegpipe"
            do_make && do_makeinstall
            files_exist "${_check[@]}" && touch ../"build_successful${bits}_gifski"
            unset audio_codecs image_demuxers gifski_ffmpeg_opts
        fi
        old_PKG_CONFIG_PATH=$PKG_CONFIG_PATH
        PKG_CONFIG_PATH=$LOCALDESTDIR/opt/gifskiffmpeg/lib/pkgconfig:$LOCALDESTDIR/opt/gifskiffmpeg/share/pkgconfig:$PKG_CONFIG_PATH
    fi

    _check=(bin-global/gifski.exe)
    if do_vcs "$SOURCE_REPO_GIFSKI"; then
        do_uninstall "${_check[@]}"
        extracommands=()
        if [[ $gifski = video ]]; then
            extracommands=("--release" "--features=video-prebuilt-static")
            do_pacman_install clang
        fi
        PKG_CONFIG="$LOCALDESTDIR/bin/ab-pkg-config-static.bat" \
            LIBCLANG_PATH="$MINGW_PREFIX/bin" do_rust "${extracommands[@]}"
        do_install "target/$CARCH-pc-windows-gnu$rust_target_suffix/release/gifski.exe" bin-global/
        do_checkIfExist
        unset extracommands
    fi
    if [[ $gifski = video ]]; then
        PKG_CONFIG_PATH=$old_PKG_CONFIG_PATH
        unset old_PKG_CONFIG_PATH
    fi
fi

_deps=("$zlib_dir"/lib/libz.a)
_check=(libxml2.a libxml2/libxml/xmlIO.h libxml-2.0.pc)
if { enabled_any libxml2 libbluray || [[ $cyanrip = y || $vlc = y ]] || ! mpv_disabled libbluray; } &&
    do_vcs "$SOURCE_REPO_LIBXML2"; then
    do_uninstall include/libxml2/libxml "${_check[@]}"
    extracommands=("-DLIBXML2_WITH_PYTHON=OFF" "-DLIBXML2_WITH_TESTS=OFF")
    [[ $standalone = y ]] || extracommands+=("-DLIBXML2_WITH_PROGRAMS=OFF")
    do_cmakeinstall "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi

_check=(libastcenc.a astc/astcenc/astcenc.h)
if [[ $ffmpeg != no ]] && enabled libastcenc; then
    do_addOption --extra-cflags="-I$LOCALDESTDIR/include/astc"
    if do_vcs "$SOURCE_REPO_ASTCENC" astc-encoder; then
        do_uninstall include/astc libastcenc.a
        # astc-encoder has no install target when only the static core is enabled.
        do_install "Source/astcenc.h" include/astc/astcenc/
        do_cmake builddir=astcenc -DASTCENC_CLI=OFF -DASTCENC_SHAREDLIB=OFF \
            -DASTCENC_ISA_SSE41=ON -DASTCENC_WERROR=OFF
        do_ninja
        do_install "Source/libastcenc-sse4.1-static.a" libastcenc.a
        do_checkIfExist
    fi
fi

_check=(libaribcaption.{a,pc} aribcaption/aribcaption.h)
if [[ $ffmpeg != no ]] && enabled libaribcaption &&
    do_vcs "$SOURCE_REPO_ARIBCAPTION"; then
    do_uninstall include/aribcaption lib/cmake/aribcaption "${_check[@]}"
    do_cmakeinstall -DARIBCC_SHARED_LIBRARY=OFF -DARIBCC_BUILD_TESTS=OFF
    do_checkIfExist
fi

if [[ $ffmpeg != no ]] && enabled libaribb24; then
    _deps=(libpng.{pc,a} libpng16.{pc,a})
    _check=(aribb24.pc libaribb24.{,l}a)
    if do_vcs "$SOURCE_REPO_ARIBB24"; then
        do_patch "https://raw.githubusercontent.com/BtbN/FFmpeg-Builds/master/patches/aribb24/12.patch"
        do_patch "https://raw.githubusercontent.com/BtbN/FFmpeg-Builds/master/patches/aribb24/13.patch"
        do_patch "https://raw.githubusercontent.com/BtbN/FFmpeg-Builds/master/patches/aribb24/17.patch"
        do_uninstall include/aribb24 "${_check[@]}"
        do_autoreconf
        do_separate_confmakeinstall --with-pic
        do_checkIfExist
    fi
fi

if [[ $mpv = y || $vlc = y ]] ||
    { [[ $ffmpeg != no ]] && enabled_any libass libfreetype {lib,}fontconfig libfribidi librsvg; }; then
    do_pacman_remove python-rst2pdf
    do_pacman_remove freetype fontconfig harfbuzz fribidi

    _check=(libfreetype.a freetype2.pc)
    [[ $ffmpeg = sharedlibs ]] && _check+=(bin-video/libfreetype-6.dll libfreetype.dll.a)
    if do_vcs "$SOURCE_REPO_FREETYPE"; then
        do_uninstall include/freetype2 bin-global/freetype-config \
            bin{,-video,-global}/libfreetype-6.dll libfreetype.dll.a "${_check[@]}"
        extracommands=(-D{harfbuzz,png,bzip2,brotli,zlib,tests}"=disabled")
        [[ $ffmpeg = sharedlibs ]] && extracommands+=(--default-library=both)
        do_mesoninstall global "${extracommands[@]}"
        [[ $ffmpeg = sharedlibs ]] && do_install "$LOCALDESTDIR"/bin-global/libfreetype-6.dll bin-video/
        do_checkIfExist
        unset extracommands
    fi

    _deps=(libfreetype.a)
    _check=(libfontconfig.a fontconfig.pc)
    if [[ $ffmpeg = sharedlibs ]]; then
        enabled_any {lib,}fontconfig && do_removeOption "--enable-(lib|)fontconfig"
        _check+=(bin-global/libfontconfig-1.dll libfontconfig.dll.a)
    fi
    if enabled_any {lib,}fontconfig &&
        do_vcs "$SOURCE_REPO_FONTCONFIG"; then
        do_uninstall include/fontconfig "${_check[@]}"
        do_pacman_install gperf
        extracommands=()
        [[ $standalone = y ]] || extracommands+=(-Dtools=disabled)
        [[ $ffmpeg = sharedlibs ]] && extracommands+=(--default-both-libraries=both)
        do_mesoninstall global -D{doc,tests}=disabled -Diconv=enabled "${extracommands[@]}"
        do_checkIfExist
        unset extracommands
    fi
    # Prevents ffmpeg from trying to link to a broken libfontconfig.dll.a
    [[ $ffmpeg = sharedlibs ]] || do_uninstall bin-global/libfontconfig-1.dll libfontconfig.dll.a

    _deps=(libfreetype.a)
    _check=(libharfbuzz.a harfbuzz.pc)
    [[ $ffmpeg = sharedlibs ]] && _check+=(libharfbuzz.dll.a bin-video/libharfbuzz-{subset-,}0.dll)
    [[ $ffmpeg != no ]] && enabled librsvg && _check+=(harfbuzz/hb-directwrite.h)
    if do_vcs "$SOURCE_REPO_HARFBUZZ"; then
        do_pacman_install ragel
        do_uninstall include/harfbuzz "${_check[@]}" libharfbuzz{-subset,}.la
        extracommands=(-D{glib,gobject,cairo,icu,tests,introspection,docs,benchmark}"=disabled")
        [[ $ffmpeg = sharedlibs ]] && extracommands+=(--default-library=both)
        [[ $ffmpeg != no ]] && enabled librsvg && extracommands+=(-Ddirectwrite=enabled)
        do_mesoninstall global "${extracommands[@]}"
        [[ $ffmpeg = sharedlibs ]] && do_install "$LOCALDESTDIR"/bin-global/libharfbuzz-{subset-,}0.dll bin-video/
        do_checkIfExist
        unset extracommands
    fi

    _check=(libfribidi.a fribidi.pc)
    [[ $standalone = y ]] && _check+=(bin-video/fribidi.exe)
    [[ $ffmpeg = sharedlibs ]] && _check+=(bin-video/libfribidi-0.dll libfribidi.dll.a)
    if do_vcs "$SOURCE_REPO_FRIBIDI"; then
        extracommands=("-Ddocs=false" "-Dtests=false")
        [[ $standalone = n ]] && extracommands+=("-Dbin=false")
        [[ $ffmpeg = sharedlibs ]] && extracommands+=(--default-library=both)
        do_mesoninstall video "${extracommands[@]}"
        do_checkIfExist
        unset extracommands
    fi

    _check=(libass.{a,pc} ass/ass{,_types}.h)
    _deps=(lib{freetype,fontconfig,harfbuzz,fribidi}.a)
    [[ $ffmpeg = sharedlibs ]] && _check+=(bin-video/libass-9.dll libass.dll.a)
    if do_vcs "$SOURCE_REPO_LIBASS"; then
        do_uninstall bin{,-video}/libass-9.dll libass.{dll.a,la} include/ass "${_check[@]}"
        extracommands=()
        if [[ $ffmpeg = sharedlibs ]]; then
            extracommands+=(--default-library=both -Dfontconfig=disabled)
        elif ! enabled_any {lib,}fontconfig; then
            extracommands+=(-Dfontconfig=disabled)
        fi
        do_mesoninstall -Dcheckasm=disabled "${extracommands[@]}"
        [[ $ffmpeg = sharedlibs ]] && do_install "$LOCALDESTDIR"/bin/libass-9.dll bin-video/
        do_checkIfExist
        unset extracommands
    fi
    if [[ $ffmpeg != sharedlibs && $ffmpeg != shared ]]; then
        _libs=(lib{freetype,harfbuzz{-subset,},fribidi,ass}.dll.a
            libav{codec,device,filter,format,util,resample}.dll.a
            lib{sw{scale,resample},postproc}.dll.a)
        for _lib in "${_libs[@]}"; do
            rm -f "$LOCALDESTDIR/lib/$_lib"
        done
        unset _lib _libs
    fi
fi

[[ $ffmpeg != no ]] && enabled gcrypt && do_pacman_install libgcrypt

curl_cli=n
[[ $standalone = y || $curl != n ]] && curl_cli=y
if [[ $curl = y ]] || { [[ $curl = n ]] && enabled libcurl; }; then
    curl=schannel
    enabled libtls && curl=libressl
    enabled openssl && curl=openssl
    enabled gnutls && curl=gnutls
    enabled mbedtls && curl=mbedtls
fi

if enabled_any gnutls librtmp || [[ $rtmpdump = y || $curl = gnutls || $vlc = y ]]; then
    do_pacman_install nettle
    grep_and_sed '__declspec\(__dllimport__\)' "$MINGW_PREFIX"/include/gmp.h \
        's|__declspec\(__dllimport__\)||g' "$MINGW_PREFIX"/include/gmp.h
    _check=(libgnutls.{,l}a gnutls.pc)
    _gnutls_ver=3.8.13
    _gnutls_hash=ffed8ec1bf09c2426d4f14aae377de4753b53e537d685e604e99a8b16ca9c97e
    if do_pkgConfig "gnutls = $_gnutls_ver" && do_wget -h $_gnutls_hash \
        "https://www.gnupg.org/ftp/gcrypt/gnutls/v${_gnutls_ver%.*}/gnutls-${_gnutls_ver}.tar.xz"; then
        do_uninstall include/gnutls "${_check[@]}"
        grep_or_sed crypt32 lib/gnutls.pc.in 's/Libs.private.*/& -lcrypt32/'
        grep_and_sed tests src/gl/Makefile.am 's|(SUBDIRS.*) tests|\1|'
        CFLAGS="-Wno-int-conversion" \
            do_separate_confmakeinstall \
            --disable-{cxx,doc,tools,tests,nls,rpath,libdane,guile,gcc-warnings} \
            --without-{p11-kit,idn,tpm} --enable-local-libopts \
            --with-included-unistring --disable-code-coverage \
            LDFLAGS="$LDFLAGS -L${LOCALDESTDIR}/lib -L${MINGW_PREFIX}/lib"
        do_checkIfExist
    fi
fi

if [[ $curl = openssl ]] || { [[ $ffmpeg != no ]] && enabled openssl; }; then
    do_pacman_install openssl
fi
hide_libressl -R
if [[ $curl = libressl ]] || { [[ $ffmpeg != no ]] && enabled libtls; }; then
    _check=(lib{crypto,ssl,tls}.{{,l}a,pc} openssl.pc tls.h)
    [[ $standalone = y ]] && _check+=(bin-global/openssl.exe)
    if do_vcs "$SOURCE_REPO_LIBRESSL" libressl; then
        do_uninstall etc/ssl include/openssl "${_check[@]}"
        _sed="man"
        [[ $standalone = y ]] || _sed="apps tests $_sed"
        sed -ri "s;(^SUBDIRS .*) $_sed;\1;" Makefile.am
        do_autogen
        do_separate_confmakeinstall global
        do_checkIfExist
        unset _sed
    fi
fi

{ enabled mbedtls || [[ $curl = mbedtls ]]; } && do_pacman_install mbedtls

if [[ $mediainfo = y || $bmx = y || $curl != n ]]; then
    do_pacman_install libunistring
    grep_and_sed dllimport "$MINGW_PREFIX"/include/unistring/woe32dll.h \
        's|__declspec \(dllimport\)||g' "$MINGW_PREFIX"/include/unistring/woe32dll.h
    _deps=("$MINGW_PREFIX/lib/libunistring.a")
    _check=(libidn2.{{,l}a,pc} idn2.h)
    [[ $standalone == y ]] && _check+=(bin-global/idn2.exe)
    if do_pkgConfig "libidn2 = 2.3.8" &&
        do_wget -h f557911bf6171621e1f72ff35f5b1825bb35b52ed45325dcdee931e5d3c0787a \
        "https://ftp.gnu.org/gnu/libidn/libidn2-2.3.8.tar.gz"; then
        do_uninstall "${_check[@]}"
        do_pacman_install gtk-doc
        [[ $standalone == y ]] || sed -ri 's|(bin_PROGRAMS = ).*|\1|g' src/Makefile.am
        # unistring also depends on iconv
        grep_or_sed '@LTLIBUNISTRING@ @LTLIBICONV@' libidn2.pc.in \
            's|(@LTLIBICONV@) (@LTLIBUNISTRING@)|\2 \1|'
        AUTOPOINT=true do_autoreconf
        do_separate_confmakeinstall global --disable-{doc,rpath,nls}
        do_checkIfExist
    fi
    _deps=(libidn2.a)
    _check=(libpsl.{a,h,pc})
    [[ $standalone == y ]] && _check+=(bin-global/psl.exe)
    if do_vcs "$SOURCE_REPO_LIBPSL"; then
        do_git_submodule
        do_uninstall libpsl.la "${_check[@]}"
        do_mesoninstall global -Druntime=libidn2 -Dtests=false
        do_checkIfExist
    fi
fi

_check=(libbrotli{common,dec,enc}.{a,pc} brotli/decode.h)
if { [[ $mediainfo = y || $bmx = y || $curl != n || $cyanrip = y || $jpegxl = y ]] ||
    { [[ $ffmpeg != no ]] && enabled libjxl; }; } &&
    do_vcs "$SOURCE_REPO_BROTLI"; then
    do_uninstall include/brotli lib/cmake/brotli "${_check[@]}"
    do_cmakeinstall -DBROTLI_BUILD_TOOLS=OFF -DBROTLI_DISABLE_TESTS=ON
    do_checkIfExist
fi

if [[ $mediainfo = y || $bmx = y || $curl != n || $cyanrip = y ]]; then
    _check=(libnghttp2.{a,pc} nghttp2/nghttp2.h)
    if do_vcs "$SOURCE_REPO_NGHTTP2"; then
        do_uninstall include/nghttp2 lib/cmake/nghttp2 "${_check[@]}"
        do_cmakeinstall -DENABLE_LIB_ONLY=ON -DBUILD_STATIC_LIBS=ON -DENABLE_DOC=OFF -DBUILD_TESTING=OFF
        grep_or_sed NGHTTP2_STATICLIB "$LOCALDESTDIR/lib/pkgconfig/libnghttp2.pc" \
            '/^Cflags:/a Cflags.private: -DNGHTTP2_STATICLIB'
        do_checkIfExist
    fi

    _check=(libcurl.{a,pc} curl/curl.h)
    case $curl in
    libressl) _deps=(libssl.a) ;;
    openssl) _deps=("$MINGW_PREFIX/lib/libssl.a") ;;
    gnutls) _deps=(libgnutls.a) ;;
    mbedtls) _deps=("$MINGW_PREFIX/lib/libmbedtls.a") ;;
    *) _deps=() ;;
    esac
    [[ $curl_cli = y ]] && _check+=(bin-global/curl.exe)
    if do_vcs "$SOURCE_REPO_CURL"; then
        do_uninstall include/curl bin-global/curl-config libcurl.la lib/cmake/CURL "${_check[@]}"
        extra_opts=(
            -DBUILD_{CURL_EXE,SHARED_LIBS,TESTING,EXAMPLES}=OFF
            -DBUILD_STATIC_{LIBS,CURL}=ON
            -DENABLE_DEBUG=OFF
            -DPICKY_COMPILER=OFF
            -DCURL_USE_{CMAKECONFIG,LIBSSH2,SCHANNEL,GNUTLS,OPENSSL,MBEDTLS}=OFF
            -DCURL_USE_{PKGCONFIG,LIBPSL}=ON
            -DCURL_BROTLI=ON
            -DCURL_WINDOWS_SSPI=ON
            -D{BROTLI,NGHTTP2}_USE_STATIC_LIBS=ON
            -DUSE_NGHTTP2=ON
            -DCURL_CA_NATIVE=OFF
            -DCURL_CA_{BUNDLE,PATH}=none
            -DUNIX=OFF
        )
        [[ $curl_cli = y ]] && extra_opts+=(-DBUILD_CURL_EXE=ON)
        case $curl in
        libressl|openssl)
            extra_opts+=(-DCURL_USE_OPENSSL=ON -DOPENSSL_USE_STATIC_LIBS=ON)
            ;;
        mbedtls) extra_opts+=(-DCURL_USE_MBEDTLS=ON) ;;
        gnutls) extra_opts+=(-DCURL_USE_GNUTLS=ON) ;;
        *) extra_opts+=(-DCURL_USE_SCHANNEL=ON -DUSE_WIN32_IDN=ON) ;;
        esac
        [[ $curl = openssl ]] && hide_libressl
        hide_conflicting_libs
        CFLAGS+=" -DGNUTLS_INTERNAL_BUILD -DPSL_STATIC" \
            do_cmakeinstall global "${extra_opts[@]}"
        hide_conflicting_libs -R
        [[ $curl = openssl ]] && hide_libressl -R
        if [[ $curl != schannel ]]; then
            _notrequired=true
            PATH=/usr/bin:$PATH do_ninja curl-ca-bundle
            unset _notrequired
            [[ -f lib/ca-bundle.crt ]] &&
                cp -f lib/ca-bundle.crt "$LOCALDESTDIR"/bin-global/curl-ca-bundle.crt
        fi
        do_checkIfExist
    fi
fi

if [[ $exitearly = EE2 ]]; then
    do_simple_print -p '\n\t'"${orange}Exit due to env var MABS_EXIT_EARLY set to EE2"
    exit 0
fi

_check=(libjpeg.{a,pc} libturbojpeg.{a,pc} jpeglib.h turbojpeg.h)
if { [[ $jpegxl = y || $jpegli = y || $libavif = y || $libheif != n ]] ||
    { [[ $ffmpeg != no || $standalone = y ]] && enabled libtesseract; } ||
    { [[ $standalone = y ]] && enabled libwebp; } ||
    { [[ $ffmpeg != no ]] && enabled libjxl; } || ! mpv_disabled lcms2; } &&
    do_vcs "$SOURCE_REPO_LIBJPEGTURBO"; then
    do_uninstall include/j{config,error,morecfg}.h lib/cmake/libjpeg-turbo "${_check[@]}"
    do_cmakeinstall -DENABLE_SHARED=OFF -DWITH_{TOOLS,TESTS}=OFF
    do_checkIfExist
fi

if { { [[ $ffmpeg != no || $standalone = y ]] && enabled libtesseract; } ||
    { [[ $standalone = y ]] && enabled libwebp; }; }; then
    _check=(libglut.a glut.pc)
    if do_vcs "$SOURCE_REPO_LIBGLUT" freeglut; then
        do_uninstall lib/cmake/FreeGLUT include/GL "${_check[@]}"
        do_cmakeinstall -D{UNIX,FREEGLUT_BUILD_DEMOS,FREEGLUT_BUILD_SHARED_LIBS}=OFF -DFREEGLUT_REPLACE_GLUT=ON
        do_checkIfExist
    fi

    _check=(liblzma.{a,pc} lzma.h)
    if do_vcs "$SOURCE_REPO_XZ"; then
        do_uninstall include/lzma lib/cmake/liblzma "${_check[@]}"
        do_cmakeinstall -DXZ_{NLS,DOC}=OFF -DXZ_TOOL_{XZ,XZDEC,LZMADEC,LZMAINFO,SCRIPTS}=OFF
        do_checkIfExist
    fi

    _check=(libzstd.{a,pc} zstd.h)
    if do_vcs "$SOURCE_REPO_ZSTD"; then
        do_uninstall include/{zdict,zstd_errors}.h lib/cmake/zstd "${_check[@]}"
        do_cmakeinstall build/cmake -DZSTD_BUILD_{PROGRAMS,SHARED,TESTS}=OFF
        do_checkIfExist
    fi

    _check=(libdeflate.{a,pc} libdeflate.h)
    if do_vcs "$SOURCE_REPO_LIBDEFLATE"; then
        do_uninstall lib/cmake/libdeflate "${_check[@]}"
        do_cmakeinstall -DLIBDEFLATE_BUILD_{SHARED_LIB,GZIP}=OFF
        do_checkIfExist
    fi

    _deps=(libglut.a "$zlib_dir"/lib/libz.a libjpeg.a liblzma.a libzstd.a libdeflate.a)
    _check=(libtiff{.a,-4.pc})
    [[ $standalone = y ]] && _check+=(bin-global/tiff{cp,dump,info,set,split}.exe)
    if do_vcs "$SOURCE_REPO_LIBTIFF"; then
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/libtiff/0001-tiffgt-Link-winmm-if-windows.patch" am
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/libtiff/0002-tiffgt-link-gl-after-glut.patch" am
        do_uninstall lib/cmake/tiff "${_check[@]}"
        extracommands=("-Dtiff-tests=OFF" "-Dtiff-docs=OFF")
        if [[ $standalone = y ]]; then
            extracommands+=("-Dtiff-tools=ON")
        else
            extracommands+=("-Dtiff-tools=OFF")
        fi
        grep_or_sed 'Requires.private' libtiff-4.pc.in \
            '/Libs:/ a\Requires.private: libjpeg liblzma zlib libzstd glut'
        LDFLAGS+=" $($PKG_CONFIG --libs zlib)" CFLAGS+=" -DFREEGLUT_STATIC $($PKG_CONFIG --cflags zlib)" \
            do_cmakeinstall global -D{webp,jbig,lerc}=OFF -Djpeg-prefer-standard=ON \
            -DCMAKE_CXX_COMPILER="$LOCALDESTDIR/bin/${CXX#ccache }.bat" "${extracommands[@]}"
        do_checkIfExist
        unset extracommands
    fi
fi

file_installed -s libtiff-4.pc &&
    grep_or_sed '-ldeflate' "$(file_installed libtiff-4.pc)" \
        's/Libs.private:.*/& -ldeflate/'

if [[ $ffmpeg != no || $standalone = y ]] && enabled libwebp; then
    do_pacman_install giflib
    _check=(libwebp{,mux}.{a,pc})
    [[ $standalone = y ]] && _check+=(libwebp{demux,decoder}.{a,pc}
    bin-global/{{c,d}webp,webpmux,webpinfo,img2webp}.exe)
    if do_vcs "$SOURCE_REPO_LIBWEBP"; then
        do_uninstall include/webp bin-global/gif2webp.exe "${_check[@]}"
        extracommands=("-DWEBP_BUILD_EXTRAS=OFF" "-DWEBP_BUILD_VWEBP=OFF")
        if [[ $standalone = y ]]; then
            extracommands+=(-DWEBP_BUILD_{{C,D,GIF2,IMG2}WEBP,ANIM_UTILS,WEBPMUX,WEBPINFO}"=ON")
        else
            extracommands+=(-DWEBP_BUILD_{{C,D,GIF2,IMG2,V}WEBP,ANIM_UTILS,WEBPMUX,WEBPINFO}"=OFF")
        fi
        CFLAGS+=" -DFREEGLUT_STATIC $($PKG_CONFIG --cflags zlib)" \
            LDFLAGS+=" $($PKG_CONFIG --libs zlib)" \
            do_cmakeinstall global -DWEBP_ENABLE_SWAP_16BIT_CSP=ON "${extracommands[@]}"
        do_checkIfExist
        unset extracommands
    fi
fi

if { [[ $jpegxl = y ]] || [[ $jpegli = y ]] || { [[ $ffmpeg != no ]] && enabled libjxl; } } ||
    ! mpv_disabled lcms2; then
    do_pacman_remove python-rst2pdf lcms2
    _check=(liblcms2{,_fast_float}.a lcms2.pc)
    [[ $standalone = y ]] && _check+=(bin-global/{jpg,link,ps,trans}icc.exe)
    [[ $standalone = y ]] && pc_exists libtiff-4 && _check+=(bin-global/tificc.exe)
    if do_vcs "$SOURCE_REPO_LCMS2"; then
        do_uninstall include/lcms2{,_fast_float,_plugin}.h "${_check[@]}"
        extracommands=(-Dtiff=disabled)
        pc_exists libtiff-4 && extracommands=(-Dtiff=enabled)
        [[ $standalone = y ]] && extracommands+=(-Dutils=true)
        LDFLAGS+=" $([[ ${extracommands[*]} = *Dtiff=enabled* ]] && $PKG_CONFIG --libs libtiff-4)" \
            do_mesoninstall global -Djpeg=enabled -Dfastfloat=true "${extracommands[@]}"
        do_checkIfExist
    fi
fi

if [[ $jpegxl = y ]] || { [[ $ffmpeg != no ]] && enabled libjxl; }; then
    _deps=(liblcms2.a)
    _check=(libjxl{{,_threads}.a,.pc} jxl/decode.h)
    [[ $jpegxl = y ]] && _check+=(bin-global/{{c,d}jxl,jxlinfo}.exe)
    if do_vcs "$SOURCE_REPO_LIBJXL"; then
        do_git_submodule
        do_uninstall "${_check[@]}" include/jxl bin-global/cjpegli.exe bin-global/djpegli.exe
        extracommands=()
        [[ $jpegxl = y ]] || extracommands=("-DJPEGXL_ENABLE_TOOLS=OFF")
        CXXFLAGS+=" -DJXL_CMS_STATIC_DEFINE -DJXL_STATIC_DEFINE -DJXL_THREADS_STATIC_DEFINE $($PKG_CONFIG --cflags zlib)" \
            LDFLAGS+=" $($PKG_CONFIG --libs zlib)" \
            do_cmakeinstall global -D{BUILD_TESTING,JPEGXL_ENABLE_{BENCHMARK,DOXYGEN,JNI,MANPAGES,OPENEXR,SJPEG,SKCMS,EXAMPLES}}=OFF \
            -DJPEGXL_{FORCE_SYSTEM_{BROTLI,LCMS2},STATIC}=ON "${extracommands[@]}"
        do_checkIfExist
        unset extracommands
    fi
fi

_deps=(liblcms2.a)
_check=(bin-global/{c,d}jpegli.exe)
if [[ $jpegli = y ]] &&
    do_vcs "$SOURCE_REPO_JPEGLI"; then
    do_git_submodule
    do_uninstall "${_check[@]}"
    do_cmakeinstall global -DBUILD_TESTING=OFF \
        -DJPEGLI_ENABLE_{BENCHMARK,DOXYGEN,FUZZERS,JNI,MANPAGES,OPENEXR,SJPEG,SKCMS}=OFF \
        -DJPEGLI_{FORCE_SYSTEM_LCMS2,STATIC}=ON -DJPEGLI_ENABLE_TOOLS=ON
    do_checkIfExist
fi

_check=(libqrencode.a libqrencode.pc qrencode.h)
if [[ $ffmpeg != no ]] && enabled libqrencode &&
    do_vcs "$SOURCE_REPO_LIBQRENCODE"; then
    do_uninstall "${_check[@]}"
    do_cmakeinstall -DWITH_TOOLS=OFF -DWITH_TESTS=OFF -DWITHOUT_PNG=ON
    do_checkIfExist
fi

_check=(libquirc.a quirc.h)
if [[ $ffmpeg != no ]] && enabled libquirc &&
    do_vcs "$SOURCE_REPO_QUIRC"; then
    do_uninstall "${_check[@]}"
    do_make libquirc.a CFLAGS="$CFLAGS -fPIC" SDL_CFLAGS=
    do_install libquirc.a
    do_install lib/quirc.h quirc.h
    do_checkIfExist
fi

_check=(librsvg-2.a librsvg-2.0.pc librsvg-2.0/librsvg/rsvg.h)
if [[ $ffmpeg != no ]] && enabled librsvg &&
    do_vcs "$SOURCE_REPO_LIBRSVG"; then
    do_pacman_install cairo pango glib2
    do_uninstall include/librsvg-2.0 "${_check[@]}"
    HOST_PKG_CONFIG=pkgconf PKG_CONFIG_ALL_STATIC=1 \
        do_mesoninstall -D{introspection,pixbuf,pixbuf-loader,docs,vala,avif,rsvg-convert}=disabled -Dtests=false
    grep_or_sed STATIC_COMPILATION "$LOCALDESTDIR/lib/pkgconfig/librsvg-2.0.pc" \
        $'/^Cflags:/a\\\nCflags.private: -DGLIB_STATIC_COMPILATION -DGOBJECT_STATIC_COMPILATION'
    do_checkIfExist
fi

if [[ $ffmpeg != no ]] && enabled opencl; then
    do_simple_print "${orange}FFmpeg and related apps will depend on OpenCL.dll$reset"
    do_pacman_remove opencl-headers
    _check=(CL/cl.h)
    if do_vcs "$SOURCE_REPO_OPENCLHEADERS"; then
        do_uninstall include/CL
        do_install CL/*.h include/CL/
        do_checkIfExist
    fi
    _check=(libOpenCL.a)
    cd_safe "$LOCALBUILDDIR"
    mkdir -p opencl && cd_safe opencl
    if do_wget -c -r -n \
        "https://raw.githubusercontent.com/KhronosGroup/OpenCL-ICD-Loader/main/loader/windows/OpenCL.def" &&
        test_newer "$PWD/OpenCL.def" "$(file_installed libOpenCL.a)"; then
        do_uninstall "${_check[@]}"
        create_build_dir
        # Generate only the import library; OpenCL.dll is provided at runtime.
        do_dlltool libOpenCL.a ../OpenCL.def -D OpenCL.dll
        do_install libOpenCL.a
        do_checkIfExist
    fi
fi

if { [[ $ffmpeg != no || $standalone = y ]] && enabled libtesseract; } ||
    ! mpv_disabled libarchive; then
    do_pacman_install libarchive
fi

if [[ $ffmpeg != no || $standalone = y ]] && enabled libtesseract; then
    do_pacman_remove python-rst2pdf tesseract-ocr
    _check=(libleptonica.{,l}a lept.pc)
    if do_vcs "$SOURCE_REPO_LEPT"; then
        do_uninstall include/leptonica "${_check[@]}"
        [[ -f configure ]] || do_autogen
        do_separate_confmakeinstall --disable-programs --without-{lib{openjpeg,webp},giflib}
        do_checkIfExist
    fi

    do_pacman_install pango asciidoc
    _check=(libtesseract.{,l}a tesseract.pc)
    if do_vcs "$SOURCE_REPO_TESSERACT"; then
        do_pacman_install docbook-xsl omp
        do_autogen
        _check+=(bin-global/tesseract.exe)
        do_uninstall include/tesseract "${_check[@]}"
        sed -i 's|Requires.private.*|& libarchive iconv libtiff-4 zlib|' tesseract.pc.in

        case $CC in
        *clang) sed -i -e 's|Libs.private.*|& -fopenmp=libomp|' tesseract.pc.in ;;
        *) sed -i -e 's|Libs.private.*|& -fopenmp -lgomp|' tesseract.pc.in ;;
        esac
        do_separate_confmakeinstall global --disable-{graphics,tessdata-prefix} \
            --without-curl \
            LIBLEPT_HEADERSDIR="$LOCALDESTDIR/include" \
            LIBS="$($PKG_CONFIG --libs iconv lept libtiff-4 libarchive)" --datadir="$LOCALDESTDIR/bin-global"
        if [[ ! -f $LOCALDESTDIR/bin-global/tessdata/eng.traineddata ]]; then
            do_pacman_install tesseract-data-eng
            mkdir -p "$LOCALDESTDIR"/bin-global/tessdata
            do_install "$MINGW_PREFIX/share/tessdata/eng.traineddata" bin-global/tessdata/
            printf '%s\n' \
                "You can get more language data here:" \
                "https://github.com/tesseract-ocr/tessdata" \
                "Just download <lang you want>.traineddata and copy it to this directory." \
                > "$LOCALDESTDIR"/bin-global/tessdata/need_more_languages.txt
        fi
        do_checkIfExist
    fi
fi

_check=(librubberband.a rubberband.pc rubberband/{rubberband-c,RubberBandStretcher,RubberBandLiveShifter}.h)
if { { [[ $ffmpeg != no ]] && enabled librubberband; } ||
    ! mpv_disabled rubberband; } &&
    do_vcs "$SOURCE_REPO_RUBBERBAND"; then
    do_uninstall "${_check[@]}"
    do_mesoninstall -D{jni,ladspa,lv2,vamp,cmdline,tests}=disabled
    grep_or_sed stdc++ "$LOCALDESTDIR/lib/pkgconfig/rubberband.pc" '/^Libs:/a Libs.private: -lstdc++'
    do_checkIfExist
fi

if [[ $ffmpeg != no ]] && enabled lv2; then
    _check=(lv2.pc lv2/core/lv2.h)
    if do_vcs "$SOURCE_REPO_LV2"; then
        do_uninstall include/lv2 lv2.h "${_check[@]}"
        do_mesoninstall -D{docs,tests,tools}=disabled -Dbundles=false
        do_checkIfExist
    fi

    _check=(libzix-0.a zix-0.pc)
    if do_vcs "$SOURCE_REPO_ZIX"; then
        do_uninstall include/zix-0 "${_check[@]}"
        do_mesoninstall -D{benchmarks,docs,tests}=disabled
        do_checkIfExist
    fi

    _check=(libserd-0.a serd-0.pc)
    if do_vcs "$SOURCE_REPO_SERD"; then
        do_uninstall include/serd-0 "${_check[@]}"
        do_mesoninstall -D{docs,tests,tools}=disabled
        do_checkIfExist
    fi

    _deps=(libserd-0.a libzix-0.a)
    _check=(libsord-0.a sord-0.pc)
    if do_vcs "$SOURCE_REPO_SORD"; then
        do_uninstall include/sord-0 "${_check[@]}"
        do_mesoninstall -D{docs,tests,tools}=disabled
        do_checkIfExist
    fi

    _deps=(lv2.pc libserd-0.a libsord-0.a)
    _check=(libsratom-0.a sratom-0.pc)
    if do_vcs "$SOURCE_REPO_SRATOM"; then
        do_uninstall include/sratom-0 "${_check[@]}"
        do_mesoninstall -D{docs,tests}=disabled
        do_checkIfExist
    fi

    _deps=(lv2.pc libserd-0.a libsord-0.a libsratom-0.a libzix-0.a)
    _check=(liblilv-0.a lilv-0.pc)
    if do_vcs "$SOURCE_REPO_LILV"; then
        do_uninstall include/lilv-0 "${_check[@]}"
        # clang.bat expands %APPDATA% in this define, lilv_config.h has the same default
        sed -i '/LILV_DEFAULT_LV2_PATH/d' meson.build
        do_mesoninstall -D{bindings_py,docs,tests,tools}=disabled
        do_checkIfExist
    fi
fi

_check=(libzimg.{,l}a zimg.pc zimg{.h,++.hpp})
if [[ $ffmpeg != no ]] && enabled_any libzimg libvmaf &&
    do_vcs "$SOURCE_REPO_ZIMG"; then
    do_git_submodule
    do_uninstall "${_check[@]}"
    do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/zimg/0001-libm_wrapper-define-__CRT__NO_INLINE-before-math.h.patch" am
    do_autoreconf
    do_separate_confmakeinstall
    do_checkIfExist
fi

_check=(libopencv_{core,imgproc}.a opencv4.pc opencv4/opencv2/core/core_c.h)
if [[ $ffmpeg != no ]] && enabled libopencv &&
    do_vcs "$SOURCE_REPO_OPENCV"; then
    do_uninstall include/opencv4 lib/cmake/opencv4 share/opencv4 share/licenses/opencv4 "${_check[@]}"
    do_cmakeinstall -DBUILD_LIST=core,imgproc -DBUILD_{TESTS,PERF_TESTS,EXAMPLES,DOCS,opencv_apps,JAVA,ZLIB}=OFF \
        -DWITH_{IPP,ITT,OPENCL,EIGEN,PROTOBUF,ADE,LAPACK,JPEG,OPENJPEG,PNG,TIFF,WEBP,OPENEXR,FFMPEG,VA,VA_INTEL}=OFF \
        -DOPENCV_GENERATE_PKGCONFIG=ON -DOPENCV_GENERATE_SETUPVARS=OFF -DOPENCV_DLLVERSION= \
        -DOPENCV_{LIB,3P_LIB}_INSTALL_PATH=lib -DOPENCV_BIN_INSTALL_PATH=bin \
        -DOPENCV_CONFIG_INSTALL_PATH=lib/cmake/opencv4 -DOPENCV_INCLUDE_INSTALL_PATH=include/opencv4 \
        -DOPENCV_OTHER_INSTALL_PATH=share/opencv4 -DOPENCV_LICENSES_INSTALL_PATH=share/licenses/opencv4
    grep_or_sed stdc++ "$LOCALDESTDIR/lib/pkgconfig/opencv4.pc" 's/^Libs.private:.*/& -lole32 -lstdc++/'
    do_checkIfExist
fi

_check=(libOpenColorIO.a OpenColorIO.pc OpenColorIO/OpenColorIO.h)
if [[ $ffmpeg != no ]] && enabled libopencolorio &&
    do_vcs "$SOURCE_REPO_OPENCOLORIO"; then
    do_uninstall include/OpenColorIO lib/cmake/OpenColorIO lib/OpenColorIO-deps "${_check[@]}"
    sed -i 's/Platform::filenameToUTF(filepath), mode/Platform::filenameToUTF(filepath).c_str(), mode/' \
        src/OpenColorIO/transforms/FileTransform.cpp
    do_cmakeinstall -DOCIO_BUILD_{APPS,TESTS,GPU_TESTS,DOCS,PYTHON,OPENFX,JAVA}=OFF -DOCIO_INSTALL_EXT_PACKAGES=MISSING \
        -DCMAKE_DISABLE_FIND_PACKAGE_{expat,yaml-cpp,Imath,pystring,minizip-ng}=ON
    do_install ext/dist/lib/lib*.a lib/OpenColorIO-deps/
    _ocio_libs=$(cd ext/dist/lib && printf '${libdir}/OpenColorIO-deps/%s ' lib*.a)
    sed -i -e '/^Cflags:/a Cflags.private: -DOpenColorIO_SKIP_IMPORTS' \
        -e "/^Libs:/a Requires.private: zlib\nLibs.private: $_ocio_libs-lgdi32 -lstdc++" \
        "$LOCALDESTDIR/lib/pkgconfig/OpenColorIO.pc"
    do_checkIfExist
    unset _ocio_libs
fi

_check=(libSvtJpegxs.a SvtJpegxs.pc svt-jpegxs/SvtJpegxs{,Dec,Enc}.h)
[[ $standalone = y ]] && _check+=(bin-global/SvtJpegxs{De,En}cApp.exe)
if [[ $ffmpeg != no ]] && enabled libsvtjpegxs &&
    do_vcs "$SOURCE_REPO_SVTJXS"; then
    do_uninstall "${_check[@]}"
    extracommands=()
    [[ $standalone = y ]] || extracommands+=(-DBUILD_APPS=OFF)
    do_cmakeinstall global -DUNIX=OFF "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi

if [[ $exitearly = EE3 ]]; then
    do_simple_print -p '\n\t'"${orange}Exit due to env var MABS_EXIT_EARLY set to EE3"
    exit 0
fi

set_title "compiling audio tools"
do_simple_print -p '\n\t'"${orange}Starting $bits compilation of audio tools${reset}"

_check=(libwavpack.a wavpack.pc wavpack/wavpack.h)
if [[ $sox != n ]] && do_vcs "$SOURCE_REPO_WAVPACK"; then
    do_pacman_remove wavpack
    do_uninstall include/wavpack lib/cmake/WavPack "${_check[@]}"
    do_cmakeinstall -DWAVPACK_BUILD_PROGRAMS=OFF -DWAVPACK_INSTALL_{CMAKE_MODULE,DOCS}=OFF -DCMAKE_ASM_COMPILER="${CC#ccache }"
    do_checkIfExist
fi

if [[ $ffmpeg != no || $sox != n ]]; then
    _check=(libopencore-amr{nb,wb}.a opencore-amr{nb,wb}.pc opencore-amrnb/interf_dec.h opencore-amrwb/dec_if.h)
    if enabled_any libopencore-amr{wb,nb} && do_vcs "$SOURCE_REPO_OPENCOREAMR" opencore-amr; then
        do_pacman_remove opencore-amr
        do_uninstall include/opencore-amr{nb,wb} libopencore-amr{nb,wb}.la "${_check[@]}"
        do_autoreconf
        do_separate_confmakeinstall --disable-examples
        do_checkIfExist
    fi
    _check=(libtwolame.a twolame.{pc,h})
    if enabled libtwolame && do_vcs "$SOURCE_REPO_TWOLAME"; then
        do_pacman_remove twolame
        do_uninstall libtwolame.la "${_check[@]}"
        do_autoreconf
        do_separate_conf --disable-sndfile
        do_make -C libtwolame
        do_makeinstall -C libtwolame
        do_install twolame.pc lib/pkgconfig/
        do_checkIfExist
    fi
    enabled libtwolame && do_addOption --extra-cflags=-DLIBTWOLAME_STATIC
    enabled libmp3lame && do_pacman_install lame
fi

_check=(libilbc.{a,pc} ilbc.h)
if [[ $ffmpeg != no ]] && enabled libilbc &&
    do_vcs "$SOURCE_REPO_LIBILBC"; then
    do_git_submodule
    do_uninstall "${_check[@]}"
    do_cmakeinstall -DUNIX=OFF
    do_checkIfExist
fi

_check=(libogg.a ogg/ogg.h ogg.pc lib/cmake/Ogg/OggConfig.cmake)
if { [[ $flac = y || $sox != n ]] || enabled_any libvorbis libtheora ||
    { [[ $standalone = y ]] && enabled_any libspeex libopus; }; } &&
    do_vcs "$SOURCE_REPO_LIBOGG"; then
    do_uninstall include/ogg libogg.la "${_check[@]}"
    do_cmakeinstall audio -DBUILD_TESTING=OFF
    do_checkIfExist
fi

_check=(libvorbis{,enc,file}.a vorbis{,enc,file}.pc vorbis/vorbisenc.h lib/cmake/Vorbis/VorbisConfig.cmake)
if enabled libvorbis && do_vcs "$SOURCE_REPO_LIBVORBIS"; then
    do_uninstall include/vorbis libvorbis{,enc,file}.la "${_check[@]}"
    do_cmakeinstall audio -DBUILD_TESTING=OFF
    do_checkIfExist
fi

_check=(libspeex.a speex.pc speex/speex.h)
[[ $standalone = y ]] && _check+=(bin-audio/speex{enc,dec}.exe)
if enabled libspeex && do_vcs "$SOURCE_REPO_SPEEX"; then
    do_pacman_remove speex
    do_uninstall include/speex libspeex.la "${_check[@]}"
    extracommands=(-Dtools=disabled)
    [[ $standalone = y ]] && extracommands=(-Dtools=enabled)
    LDFLAGS+=" -lwinmm" do_mesoninstall audio -Dtest-binaries=disabled -Dvorbis-psy=enabled "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi

_check=(libFLAC{,++}.a flac{,++}.pc)
[[ $flac = y && $standalone = y ]] && _check+=(bin-audio/{,meta}flac.exe)
if { [[ $flac = y || $sox != n ]] || { [[ $standalone = y ]] && enabled_any libvorbis libopus; }; } &&
    do_vcs "$SOURCE_REPO_FLAC"; then
    do_pacman_remove flac
    do_uninstall include/FLAC{,++} share/aclocal/libFLAC{,++}.m4 bin-audio/{,meta}flac.exe "${_check[@]}"
    extracommands=()
    [[ $flac = y ]] || extracommands+=(-DBUILD_PROGRAMS=OFF)
    do_cmakeinstall audio -DBUILD_{DOCS,EXAMPLES,TESTING}=OFF -DINSTALL_MANPAGES=OFF "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi
grep_and_sed dllimport "$LOCALDESTDIR"/include/FLAC++/export.h \
        's|__declspec\(dllimport\)||g' "$LOCALDESTDIR"/include/FLAC{,++}/export.h
grep_or_sed pthread "$LOCALDESTDIR/lib/pkgconfig/flac.pc" 's/Libs.private: /&-pthread /;s/Cflags: .*/& -pthread/'

_check=(libvo-amrwbenc.{,l}a vo-amrwbenc.pc)
if [[ $ffmpeg != no || $sox != n ]] && enabled libvo-amrwbenc &&
    do_vcs "$SOURCE_REPO_VOAMRWBENC"; then
    do_uninstall include/vo-amrwbenc "${_check[@]}"
    do_autoreconf
    do_separate_confmakeinstall
    do_checkIfExist
fi

if { [[ $ffmpeg != no ]] && enabled_any libfdk-aac libfdk-xhe-aac; } || [[ $fdkaac = y ]]; then
    _check=(libfdk-aac.a libfdk-xhe-aac.a fdk-aac.pc fdk-xhe-aac.pc)
    if do_vcs "$SOURCE_REPO_FDKAAC"; then
        do_uninstall include/fdk-aac include/fdk-xhe-aac \
            libfdk-aac.la "${_check[@]}"
        do_cmakeinstall audio -DBUILD_SHARED_LIBS=OFF
        do_checkIfExist
    fi
    _check=(bin-audio/fdkaac.exe)
    _deps=(libfdk-aac.a)
    if [[ $standalone = y ]] &&
        do_vcs "$SOURCE_REPO_FDKAACEXE" bin-fdk-aac; then
        do_uninstall "${_check[@]}"
        do_cmakeinstall audio -DFDKAAC_BUILD_FDK_AAC=OFF
        do_checkIfExist
    fi
fi

_check=(bin-audio/faac.exe)
if [[ $faac = y ]] &&
    do_vcs "$SOURCE_REPO_FAAC"; then
    do_uninstall libfaac.a faac{,cfg}.h "${_check[@]}"
    _notrequired=true
    do_mesoninstall audio
    do_checkIfExist
    unset _notrequired
fi

_check=(bin-audio/exhale.exe)
if [[ $exhale = y ]] &&
    do_vcs "$SOURCE_REPO_EXHALE"; then
    do_uninstall "${_check[@]}"
    _notrequired=true
    do_cmakeinstall audio
    do_checkIfExist
    unset _notrequired
fi

_check=(bin-audio/ogg{enc,dec}.exe)
_deps=(ogg.pc vorbis.pc)
if [[ $standalone = y ]] && enabled libvorbis &&
    do_vcs "$SOURCE_REPO_VORBIS_TOOLS"; then
    do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/vorbis-tools/0001-getopt-just-remove-it.patch" am
    do_autoreconf
    do_uninstall "${_check[@]}"
    extracommands=()
    enabled libspeex || extracommands+=(--without-speex)
    do_separate_conf --disable-{ogg123,vorbiscomment,vcut,ogginfo} \
        --with-lib{iconv,intl}-prefix="$MINGW_PREFIX" "${extracommands[@]}"
    do_make
    do_install oggenc/oggenc.exe oggdec/oggdec.exe bin-audio/
    do_checkIfExist
    unset extracommands
fi

_check=(libopus.a opus.pc opus/opus.h)
if enabled libopus && do_vcs "$SOURCE_REPO_OPUS"; then
    do_pacman_remove opus
    do_uninstall include/opus "${_check[@]}"
    do_cmakeinstall -DOPUS_BUILD_{PROGRAMS,SHARED_LIBRARY,TESTING}=OFF
    do_checkIfExist
fi

if enabled libopus && [[ $standalone = y || $sox != n ]]; then
    do_pacman_install openssl
    hide_libressl
    do_pacman_remove opusfile
    _check=(libopus{file,url}.{,l}a opus{file,url}.pc opus/opusfile.h)
    _deps=(ogg.pc opus.pc "$MINGW_PREFIX"/lib/pkgconfig/libssl.pc)
    if do_vcs "$SOURCE_REPO_OPUSFILE"; then
        do_uninstall "${_check[@]}"
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/opusfile/0001-Disable-cert-store-integration-if-OPENSSL_VERSION_NU.patch" am
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/opusfile/0002-configure-Only-add-std-c89-if-not-mingw-because-of-c.patch" am
        do_autogen
        do_separate_confmakeinstall --disable-{examples,doc}
        do_checkIfExist
    fi

    _check=(libopusenc.{{,l}a,pc} opus/opusenc.h)
    _deps=(opus.pc)
    if [[ $standalone = y || $sox = ng || $sox = both ]] && do_vcs "$SOURCE_REPO_LIBOPUSENC"; then
        do_pacman_remove libopusenc
        do_uninstall "${_check[@]}"
        do_autogen
        do_separate_confmakeinstall --disable-{examples,doc}
        do_checkIfExist
    fi

    _check=(bin-audio/opusenc.exe)
    _deps=(opusfile.pc libopusenc.pc)
    if [[ $standalone = y ]] && do_vcs "$SOURCE_REPO_OPUSEXE"; then
        _check+=(bin-audio/opus{dec,info}.exe)
        do_uninstall "${_check[@]}"
        do_autogen
        do_separate_confmakeinstall audio
        do_checkIfExist
    fi
    hide_libressl -R
fi

_check=(libsoxr.a soxr.h)
if [[ $ffmpeg != no ]] && enabled libsoxr &&
    do_vcs "$SOURCE_REPO_LIBSOXR" libsoxr; then
    do_uninstall "${_check[@]}"
    do_cmakeinstall -D{WITH_LSR_BINDINGS,BUILD_TESTS,WITH_OPENMP}=off
    do_checkIfExist
fi

_check=(libcodec2.a codec2.pc codec2/codec2.h)
if [[ $ffmpeg != no ]] && enabled libcodec2; then
    [[ $standalone = y ]] && _check+=(bin-audio/c2{enc,dec}.exe)
    if do_vcs "$SOURCE_REPO_CODEC2"; then
        do_uninstall all include/codec2 "${_check[@]}"
        sed -i 's|if(WIN32)|if(FALSE)|g' CMakeLists.txt
        if enabled libspeex; then
            # rename same-named symbols copied from speex
            grep -ERl "\b(lsp|lpc)_to_(lpc|lsp)" --include="*.[ch]" | \
                xargs -r sed -ri "s;((lsp|lpc)_to_(lpc|lsp));c2_\1;g"
        fi
        do_cmakeinstall -D{UNITTEST,INSTALL_EXAMPLES}=off \
            -DCMAKE_INSTALL_BINDIR="$(pwd)/build-$bits/_bin"
        # codec2 still builds c2enc and c2dec, but no longer installs them
        [[ $standalone = y ]] && do_install src/c2{enc,dec}.exe bin-audio/
        do_checkIfExist
    fi
fi

if [[ $standalone = y ]] && enabled libmp3lame; then
    _check=(bin-audio/lame.exe)
    if files_exist "${_check[@]}" &&
        grep -q "LAME4.1" "$LOCALDESTDIR/bin-audio/lame.exe"; then
        do_print_status "lame 4.1" "$green" "Up-to-date"
    elif do_wget_sf \
            -h 9e429838b6f7d222c1c8b13aba22adf51a3dbb5e85ef835a1a9dc3d17967bb11 \
            "lame/lame/4.1/lame-4.1.tar.gz"; then
        do_uninstall include/lame libmp3lame.{,l}a "${_check[@]}"
        do_pacman_install mpg123
        _mingw_patches_lame="https://raw.githubusercontent.com/msys2/MINGW-packages/master/mingw-w64-lame"
        do_patch "$_mingw_patches_lame/0008-skip-termcap.patch"
        do_autoreconf
        do_separate_conf
        do_make
        do_install frontend/lame.exe bin-audio/
        do_checkIfExist
        unset _mingw_patches_lame
    fi
fi

_check=(libgme.{a,pc})
if [[ $ffmpeg != no ]] && enabled libgme &&
    do_vcs "$SOURCE_REPO_LIBGME"; then
    do_uninstall include/gme "${_check[@]}"
    do_cmakeinstall -DENABLE_UBSAN=OFF -DGME_BUILD_EXAMPLES=OFF
    grep_and_sed '-lz' "$LOCALDESTDIR/lib/pkgconfig/libgme.pc" \
        '/Version:/a\
Requires: zlib
s|[[:blank:]]*-lz||'
    do_checkIfExist
fi

_check=(libbs2b.{{,l}a,pc})
if [[ $ffmpeg != no ]] && enabled libbs2b && do_pkgConfig "libbs2b = 3.1.0" &&
    do_wget_sf -h c1486531d9e23cf34a1892ec8d8bfc06 "bs2b/libbs2b/3.1.0/libbs2b-3.1.0.tar.bz2"; then
    do_uninstall include/bs2b "${_check[@]}"
    # sndfile check is disabled since we don't compile binaries anyway
    grep -q sndfile configure && sed -i '20119,20133d' configure
    sed -i "s|bin_PROGRAMS = .*||" src/Makefile.in
    do_separate_confmakeinstall
    do_checkIfExist
fi

_check=(libsndfile.a sndfile.{h,pc})
if [[ $sox != n ]] && do_vcs "$SOURCE_REPO_SNDFILE" sndfile; then
    do_uninstall include/sndfile.hh "${_check[@]}"
    do_cmakeinstall -DBUILD_EXAMPLES=off -DBUILD_TESTING=off -DBUILD_PROGRAMS=OFF
    do_checkIfExist
fi

_check=(bin-audio/sox.exe sox.pc)
_deps=(libsndfile.a opus.pc "$MINGW_PREFIX"/lib/libmp3lame.a)
if [[ $sox = y || $sox = both ]]; then
    do_pacman_install libmad
    do_pacman_install libid3tag
    extracommands=()
    enabled libopus || extracommands+=(--without-opus)
    if do_vcs "$SOURCE_REPO_SOX" sox; then
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/sox/0001-sox_version-fold-function-into-sox_version_info.patch" am
        do_patch "https://raw.githubusercontent.com/msys2/MINGW-packages/master/mingw-w64-sox/0001-ucrt-no-rewind-pipe.patch"
        do_uninstall sox.{pc,h} bin-audio/{soxi,play,rec}.exe libsox.{,l}a "${_check[@]}"
        do_autoreconf
        extralibs=(-lshlwapi -lz)
        extracflags=()
        if enabled libmp3lame; then
            mapfile -t -O "${#extralibs[@]}" extralibs < <($PKG_CONFIG --libs lame)
            mapfile -t -O "${#extracflags[@]}" extracflags < <($PKG_CONFIG --cflags lame)
        else
            extracommands+=(--without-lame)
        fi
        enabled_any libopencore-amr{wb,nb} &&
            extralibs+=(-lvo-amrwbenc) ||
            extracommands+=(--without-amr{wb,nb})
        if enabled libtwolame; then
            mapfile -t -O "${#extralibs[@]}" extralibs < <($PKG_CONFIG --libs twolame)
            mapfile -t -O "${#extracflags[@]}" extracflags < <($PKG_CONFIG --cflags twolame)
        else
            extracommands+=(--without-twolame)
        fi
        enabled libvorbis || extracommands+=(--without-oggvorbis)
        hide_conflicting_libs
        sed -i 's|found_libgsm=yes|found_libgsm=no|g' configure
        do_separate_conf --disable-symlinks ac_cv_lib_winmm_waveOutOpen=yes LIBS="-L$LOCALDESTDIR/lib ${extralibs[*]}" CFLAGS="${extracflags[*]} $CFLAGS" "${extracommands[@]}"
        do_make
        do_install src/sox.exe bin-audio/
        do_install sox.pc
        hide_conflicting_libs -R
        do_checkIfExist
        unset extralibs
    fi
    unset extracommands
fi

_check=(libspeexdsp.a speexdsp.pc speex/speex_preprocess.h)
if [[ $sox = ng || $sox = both ]] && do_vcs "$SOURCE_REPO_SPEEXDSP"; then
    do_pacman_remove speexdsp
    do_uninstall include/speex/speex{dsp_{config_,}types,_echo,_jitter,_resampler}.h libspeexdsp.la "${_check[@]}"
    do_autogen
    do_separate_confmakeinstall --disable-examples
    do_checkIfExist
fi

# The _ng suffix lets both versions be installed side by side.
_check=(bin-audio/sox_ng.exe sox_ng.pc)
_deps=(libsndfile.a opus.pc "$MINGW_PREFIX"/lib/libmp3lame.a)
if [[ $sox = ng || $sox = both ]]; then
    do_pacman_install libmad libid3tag
    extracommands=()
    enabled libopus || extracommands+=(--without-opus)
    if do_vcs "$SOURCE_REPO_SOX_NG" sox_ng; then
        do_uninstall sox_ng.{pc,h} bin-audio/{soxi,play,rec}_ng.exe libsox_ng.{,l}a "${_check[@]}"
        do_autoreconf
        extralibs=(-lshlwapi -lz)
        extracflags=()
        if enabled libmp3lame; then
            mapfile -t -O "${#extralibs[@]}" extralibs < <($PKG_CONFIG --libs lame)
            mapfile -t -O "${#extracflags[@]}" extracflags < <($PKG_CONFIG --cflags lame)
        else
            extracommands+=(--without-lame)
        fi
        enabled_any libopencore-amr{wb,nb} &&
            extralibs+=(-lvo-amrwbenc) ||
            extracommands+=(--without-amr{wb,nb})
        if enabled libtwolame; then
            mapfile -t -O "${#extralibs[@]}" extralibs < <($PKG_CONFIG --libs twolame)
            mapfile -t -O "${#extracflags[@]}" extracflags < <($PKG_CONFIG --cflags twolame)
        else
            extracommands+=(--without-twolame)
        fi
        enabled libvorbis || extracommands+=(--without-oggvorbis)
        hide_conflicting_libs
        sed -i 's|found_libgsm=yes|found_libgsm=no|g' configure
        # AudioToolboxWrapper (for ffmpeg's audiotoolbox) installs a stub CoreAudio/CoreAudio.h,
        # which sox_ng's configure would otherwise take for macOS CoreAudio
        do_separate_conf --disable-symlinks --with-distro=media-autobuild_suite --without-coreaudio \
            LIBS="-L$LOCALDESTDIR/lib ${extralibs[*]}" CFLAGS="${extracflags[*]} $CFLAGS" "${extracommands[@]}"
        do_make
        do_install src/sox_ng.exe bin-audio/
        do_install sox_ng.pc
        hide_conflicting_libs -R
        do_checkIfExist
        unset extralibs extracflags
    fi
    unset extracommands
fi

_check=(libopenmpt.{a,pc})
if [[ $ffmpeg != no ]] && enabled libopenmpt &&
    do_vcs "$SOURCE_REPO_LIBOPENMPT"; then
    do_uninstall include/libopenmpt "${_check[@]}"
    mkdir bin 2> /dev/null
    extracommands=("CONFIG=mingw64-win64" "AR=ar" "STATIC_LIB=1" "SHARED_LIB=0" "EXAMPLES=0" "OPENMPT123=0"
        "TEST=0" "OS=" "CC=$CC" "CXX=$CXX" "MINGW_COMPILER=${CC##* }")
    log clean make clean "${extracommands[@]}"
    do_makeinstall PREFIX="$LOCALDESTDIR" "${extracommands[@]}"
    sed -i 's/Libs.private.*/& -lrpcrt4/' "$LOCALDESTDIR/lib/pkgconfig/libopenmpt.pc"
    do_checkIfExist
    unset extracommands
fi

_check=(libmysofa.{a,pc} mysofa.h)
if [[ $ffmpeg != no ]] && enabled libmysofa &&
    do_vcs "$SOURCE_REPO_LIBMYSOFA"; then
    do_uninstall "${_check[@]}"
    do_cmakeinstall -DBUILD_TESTS=no -DCODE_COVERAGE=OFF
    do_checkIfExist
fi

_check=(libflite.a flite/flite.h)
if enabled libflite && do_vcs "$SOURCE_REPO_FLITE"; then
    do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/flite/0001-tools-find_sts_main.c-Include-windows.h-before-defin.patch" am
    do_uninstall libflite_cmu_{grapheme,indic}_{lang,lex}.a \
        libflite_cmu_us_{awb,kal,kal16,rms,slt}.a \
        libflite_{cmulex,usenglish,cmu_time_awb}.a "${_check[@]}" include/flite
    log clean make clean
    do_configure --bindir="$LOCALDESTDIR"/bin-audio --disable-shared \
        --with-audio=none
    do_make && do_makeinstall
    do_checkIfExist
fi

_check=(libshine.{,l}a shine.pc shine/shine.h)
[[ $standalone = y ]] && _check+=(bin-audio/shineenc.exe)
if enabled libshine && do_vcs "$SOURCE_REPO_SHINE"; then
    do_uninstall "${_check[@]}"
    do_autoreconf
    extracommands=(--disable-wasm)
    [[ $standalone = n ]] && extracommands+=(--disable-shineenc)
    do_separate_confmakeinstall audio "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi

_check=(openal.pc libopenal.a)
if { { [[ $ffmpeg != no ]] &&
    enabled openal; } || mpv_enabled openal; } &&
    do_vcs "$SOURCE_REPO_OPENAL"; then
    do_uninstall "${_check[@]}"
    do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/openal-soft/0001-CMake-Fix-issues-for-mingw-w64.patch" am
    do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/openal-soft/0002-CMake-include-gsl-include-for-main-lib-too.patch" am
    grep_or_sed '<cstdlib>' common/pffft.cpp 's/^#include <cstdint>$/&\n#include <cstdlib>/'
    CC=${CC/ccache /}.bat CXX=${CXX/ccache /}.bat \
        do_cmakeinstall -DLIBTYPE=STATIC -DALSOFT_UTILS=OFF -DALSOFT_EXAMPLES=OFF -DALSOFT_ENABLE_MODULES=OFF \
            -DCMAKE_CXX_SCAN_FOR_MODULES=OFF
    sed -i -e 's/Libs.private.*/& -luuid -lole32/' \
        -e '/^Cflags:/a Cflags.private: -DAL_LIBTYPE_STATIC' \
        "$LOCALDESTDIR/lib/pkgconfig/openal.pc" # uuid is for FOLDERID_* stuff
    do_checkIfExist
fi

_check=(liblc3.a lc3.pc)
if [[ $ffmpeg != no ]] && enabled liblc3 &&
    do_vcs "$SOURCE_REPO_LIBLC3"; then
    do_uninstall "${_check[@]}"
    if [[ $standalone = y ]]; then
        _check+=(bin-audio/{d,e}lc3.exe)
        LDFLAGS+=" -lpthread" do_mesoninstall audio -Dtools=true
    else
        do_mesoninstall audio
    fi
    do_checkIfExist
fi

_check=(libmpeghdec.a mpeghdec.pc mpeghdec/{mpeghexport,mpeghdecoder}.h)
[[ $standalone = y ]] && _check+=(mpeghdec/mpeghUIManager.h
    bin-audio/{mpeghDecoder,mpeghUiManager}.exe)
if [[ $ffmpeg != no ]] && enabled libmpeghdec &&
    do_vcs "$SOURCE_REPO_MPEGHDEC"; then
    do_patch "https://github.com/Fraunhofer-IIS/mpeghdec/compare/main...1480c1:mpeghdec:mabs.patch" am
    do_uninstall include/mpeghdec "${_check[@]}"
    if [[ $standalone = y ]]; then
        extracommands=(-Dmpeghdec_BUILD_BINARIES=ON -Dmpeghdec_BUILD_UIMANAGER=ON)
    else
        extracommands=(-Dmpeghdec_BUILD_BINARIES=OFF -Dmpeghdec_BUILD_UIMANAGER=OFF)
    fi
    # Avoid bundled FDK symbol collisions with libfdk-aac.
    do_cmakeinstall "${extracommands[@]}" -Dmpeghdec_SYMBOL_PREFIX=ON \
        -DCMAKE_INSTALL_DATAROOTDIR=lib
    [[ $standalone = y ]] &&
        do_install bin/{mpeghDecoder,mpeghUiManager}.exe bin-audio/
    sed -i 's/^Cflags:.*/& -DMPEGHDEC_STATIC/' "$LOCALDESTDIR/lib/pkgconfig/mpeghdec.pc"
    do_checkIfExist
    unset extracommands
fi

_check=(bin/atw_ldwrapper libAudioToolboxWrapper.a)
if [[ $ffmpeg != no ]] && enabled audiotoolbox; then
    _deps=(bin-video/{ASL,CoreAudioToolbox,CoreFoundation,libdispatch,libicuin,libicuuc,objc}.dll)
    if { ! files_exist "${_deps[@]}" ||
        ! compgen -G "$LOCALDESTDIR/bin-video/icudt*.dll" > /dev/null; } &&
        do_wget -r -n "https://www.apple.com/itunes/download/win64" iTunes64Setup.exe; then
        rm -rf iTunes64 && mkdir iTunes64 && cd_safe iTunes64
        log extract 7z e -y ../iTunes64Setup.exe iTunes64.msi
        MSYS2_ARG_CONV_EXCL='*' log extract.msi msiexec /a "$(cygpath -w iTunes64.msi)" /qn \
            TARGETDIR="$(cygpath -w "$PWD/root")"
        do_install root/iTunes/{ASL,CoreAudioToolbox,CoreFoundation,icudt*,libdispatch,libicuin,libicuuc,objc}.dll \
            bin-video/
        cd_safe ..
        rm -rf iTunes64 iTunes64Setup.exe
    fi

    if do_vcs "$SOURCE_REPO_AUDIOTOOLBOX"; then
        do_uninstall "${_check[@]}"
        do_cmakeinstall
        do_checkIfExist
    fi
fi

if [[ $exitearly = EE4 ]]; then
    do_simple_print -p '\n\t'"${orange}Exit due to env var MABS_EXIT_EARLY set to EE4"
    exit 0
fi

set_title "compiling video tools"
do_simple_print -p '\n\t'"${orange}Starting $bits compilation of video tools${reset}"

_deps=(gnutls.pc)
_check=(librtmp.{a,pc})
[[ $rtmpdump = y || $standalone = y ]] && _check+=(bin-video/rtmpdump.exe)
if { [[ $rtmpdump = y ]] ||
    { [[ $ffmpeg != no ]] && enabled librtmp; }; } &&
    do_vcs "$SOURCE_REPO_LIBRTMP" librtmp; then
    [[ $rtmpdump = y || $standalone = y ]] && _check+=(bin-video/rtmp{suck,srv,gw}.exe)
    do_uninstall include/librtmp "${_check[@]}"
    [[ -f librtmp/librtmp.a ]] && log "clean" make clean

    _rtmp_pkgver() {
        printf '%s-%s-%s_%s-%s-static' \
            "$(grep -oP "(?<=^VERSION=).+" Makefile)" \
            "$(git log -1 --format=format:%cd-g%h --date=format:%Y%m%d)" \
            "GnuTLS" \
            "$($PKG_CONFIG --modversion gnutls)" \
            "$CARCH"
    }
    do_makeinstall XCFLAGS="$CFLAGS -I$MINGW_PREFIX/include" XLDFLAGS="$LDFLAGS" SHARED= \
        SYS=mingw prefix="$LOCALDESTDIR" bindir="$LOCALDESTDIR"/bin-video \
        sbindir="$LOCALDESTDIR"/bin-video mandir="$LOCALDESTDIR"/share/man \
        CRYPTO=GNUTLS LIB_GNUTLS="$($PKG_CONFIG --libs gnutls) -lz" \
        VERSION="$(_rtmp_pkgver)"
    do_checkIfExist
    unset _rtmp_pkgver
fi

_check=(libvpx.a vpx.pc)
[[ $standalone = y || $av1an = y ]] && _check+=(bin-video/vpxenc.exe)
if { { [[ $ffmpeg != no ]] && enabled libvpx; } || [[ $vpx = y ]]; } &&
    do_vcs "$SOURCE_REPO_VPX" vpx; then
    do_pacman_install yasm
    extracommands=()
    [[ -f config.mk ]] && log "distclean" make distclean
    [[ $standalone = y || $av1an = y ]] && _check+=(bin-video/vpxdec.exe) ||
        extracommands+=(--disable-{examples,webm-io,libyuv,postproc})
    do_uninstall include/vpx "${_check[@]}"
    # Work around for semaphore.h not having struct _timespec64 info
    grep_or_sed sys/timeb.h vp8/common/threading.h \
        '/<semaphore.h>/ i\#include <sys/timeb.h>'
    create_build_dir
    [[ $ffmpeg = sharedlibs ]] || extracommands+=(--enable-{vp9-postproc,vp9-highbitdepth})
    get_external_opts extracommands
    config_path=.. do_configure --target="x86_64-win64-gcc" \
        --disable-{shared,unit-tests,docs,install-bins} \
        "${extracommands[@]}"
    sed -i 's;HAVE_GNU_STRIP=yes;HAVE_GNU_STRIP=no;' -- ./*.mk
    do_make
    do_makeinstall
    [[ $standalone = y || $av1an = y ]] && do_install vpx{enc,dec}.exe bin-video/
    do_checkIfExist
    unset extracommands
else
    pc_exists vpx || do_removeOption --enable-libvpx
fi

_deps=(libzimg.a)
_check=(libvmaf.{a,pc} libvmaf/libvmaf.h)
[[ $standalone = y ]] && _check+=(bin-video/vmaf.exe)
if [[ $ffmpeg != no ]] && enabled libvmaf &&
    do_vcs "$SOURCE_REPO_LIBVMAF"; then
    do_uninstall share/model "${_check[@]}"
    do_pacman_install -m vim # for built_in_models
    cd_safe libvmaf
    extracommands=()
    [[ $standalone = y ]] || extracommands+=(-Denable_tools=false)
    do_mesoninstall video -Denable_{float,zimg}=true -Dbuilt_in_models=true \
        -Denable_{tests,docs}=false "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi
file_installed -s libvmaf.dll.a && rm "$(file_installed libvmaf.dll.a)"

_check=(libaom.a aom.pc)
[[ $aom = y || $standalone = y || $av1an = y ]] && _check+=(bin-video/aom{dec,enc}.exe)
if { [[ $aom = y ]] || [[ $libavif = y ]] || { [[ $ffmpeg != no ]] && enabled libaom; }; } &&
    do_vcs "$SOURCE_REPO_LIBAOM"; then
    extracommands=("-DENABLE_EXAMPLES=off")
    if [[ $aom != y ]] && [[ $standalone != y ]] && [[ $av1an != y ]]; then
        extracommands+=("-DENABLE_APPS=off")
    fi
    do_uninstall include/aom "${_check[@]}"
    get_external_opts extracommands
    do_cmakeinstall video -DENABLE_{DOCS,TOOLS,TEST{S,DATA}}=off \
        -DENABLE_NASM=on -DFORCE_HIGHBITDEPTH_DECODING=0 "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi

_check=(libdav1d.a dav1d.pc dav1d/dav1d.h)
[[ $standalone = y ]] && _check+=(bin-video/dav1d.exe)
if { [[ $dav1d = y ]] || [[ $libavif = y ]] || [[ $vlc = y ]] || { [[ $ffmpeg != no ]] && enabled libdav1d; }; } &&
    do_vcs "$SOURCE_REPO_DAV1D"; then
    do_uninstall include/dav1d "${_check[@]}"
    extracommands=()
    [[ $standalone = y ]] || extracommands=("-Denable_tools=false")
    do_mesoninstall video -Denable_{tests,examples}=false "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi

_check=()
{ [[ $rav1e = y ]] || [[ $av1an = y ]] ||
    { enabled librav1e && [[ $standalone = y ]]; } } &&
    _check+=(bin-video/rav1e.exe)
{ enabled librav1e || [[ $libavif = y ]]; } && _check+=(librav1e.a rav1e.pc rav1e/rav1e.h)
if { [[ $rav1e = y ]] || [[ $libavif = y ]] || enabled librav1e; } &&
    do_vcs "$SOURCE_REPO_LIBRAV1E"; then
    do_uninstall "${_check[@]}" include/rav1e

    # We want to hide libgit2 unless we have a static library
    _libgit2_pc="$MINGW_PREFIX/lib/pkgconfig/libgit2.pc"
    if ! [[ -f $MINGW_PREFIX/lib/libgit2.a ]]; then
        if  [[ -f $_libgit2_pc ]]; then
            mv -f "$_libgit2_pc"{,.dyn}
        fi
    else
        if ! [[ -f $_libgit2_pc ]]; then
            cp -f "$_libgit2_pc"{.dyn,}
        fi
    fi
    unset _libgit2_pc

    # standalone binary
    if [[ $rav1e = y || $standalone = y || $av1an = y ]]; then
        PKG_CONFIG="$LOCALDESTDIR/bin/ab-pkg-config-static.bat" \
            do_rust --profile release-no-lto
        find "target/$CARCH-pc-windows-gnu$rust_target_suffix" -name "rav1e.exe" | while read -r f; do
            do_install "$f" bin-video/
        done
    fi

    # C lib
    if [[ $libavif = y ]] || enabled librav1e; then
        rm -f "$CARGO_HOME/config" 2> /dev/null
        PKG_CONFIG="$LOCALDESTDIR/bin/ab-pkg-config-static.bat" \
            log "install-rav1e-c" cargo capi install \
            --release --jobs "$cpuCount" --prefix="$LOCALDESTDIR" \
            --destdir="$PWD/install-$bits"

        do_install "$(find "install-$bits/" -name "librav1e.a")" lib/
        do_install "$(find "install-$bits/" -name "rav1e.pc")" lib/pkgconfig/
        sed -i 's/\\/\//g' "$LOCALDESTDIR/lib/pkgconfig/rav1e.pc" >/dev/null 2>&1
        do_install "$(find "install-$bits/" -name "rav1e")"/*.h include/rav1e/
    fi

    do_checkIfExist
    # add allow-multiple-definition to the .pc file to fix linking with other rust libraries
    sed -i 's/Libs.private:.*/& -Wl,--allow-multiple-definition/' "$LOCALDESTDIR/lib/pkgconfig/rav1e.pc" >/dev/null 2>&1
fi

_check=(libSvtAv1Enc.a SvtAv1Enc.pc)
extracommands=(-DBUILD_APPS=OFF)
if [[ $standalone = y || $svtav1 = y || $av1an = y ]]; then
    _check+=(bin-video/SvtAv1EncApp.exe)
    extracommands=(-DBUILD_APPS=ON)
fi
if { [[ $svtav1 = y ]] || { [[ $ffmpeg != no ]] && enabled libsvtav1; }; } &&
    do_vcs "$SOURCE_REPO_SVTAV1"; then
    do_uninstall include/svt-av1 "${_check[@]}" include/svt-av1
    do_cmakeinstall video -DUNIX=OFF -DENABLE_AVX512=ON "${extracommands[@]}"
    do_checkIfExist
fi
unset extracommands

if [[ $libavif = y ]]; then
    do_pacman_remove python-rst2pdf
    do_pacman_install libyuv
    _check=(libavif.{a,pc} avif/avif.h)
    [[ $standalone = y ]] && _check+=(bin-video/avif{enc,dec}.exe)
    if { pc_exists "aom" || pc_exists "dav1d" || pc_exists "rav1e" || pc_exists "SvtAv1Enc"; } &&
        do_vcs "$SOURCE_REPO_LIBAVIF"; then
        # chop off any .lib suffixes that is attached to a library name
        grep_and_sed '\.lib' CMakeLists.txt 's|(\w)\.lib\b|\1|g'
        do_uninstall "${_check[@]}"
        extracommands=()
        pc_exists "dav1d" && extracommands+=("-DAVIF_CODEC_DAV1D=SYSTEM")
        pc_exists "rav1e" && extracommands+=("-DAVIF_CODEC_RAV1E=SYSTEM")
        pc_exists "aom" && extracommands+=("-DAVIF_CODEC_AOM=SYSTEM")
        pc_exists "SvtAv1Enc" && extracommands+=("-DAVIF_CODEC_SVT=SYSTEM")
        case $standalone in
        y) extracommands+=("-DAVIF_BUILD_APPS=ON") ;;
        *) extracommands+=("-DAVIF_BUILD_APPS=OFF") ;;
        esac
        do_cmakeinstall video -DAVIF_ENABLE_WERROR=OFF "${extracommands[@]}"
        do_checkIfExist
        unset extracommands
    fi
fi

_check=(libkvazaar.a kvazaar.pc kvazaar.h)
[[ $standalone = y || $other265 = y ]] && _check+=(bin-video/kvazaar.exe)
if { [[ $other265 = y ]] || { [[ $ffmpeg != no ]] && enabled libkvazaar; }; } &&
    do_vcs "$SOURCE_REPO_LIBKVAZAAR"; then
    do_uninstall kvazaar_version.h libkvazaar.la "${_check[@]}"
    extracommands=(-DBUILD_KVAZAAR_BINARY=OFF)
    [[ $standalone = y || $other265 = y ]] && extracommands=(-DBUILD_KVAZAAR_BINARY=ON)
    CFLAGS+=" -fno-asynchronous-unwind-tables" \
        do_cmakeinstall video -DBUILD_TESTS=OFF -DGIT_SUBMODULE=OFF "${extracommands[@]}"
    grep_or_sed pthread "$LOCALDESTDIR/lib/pkgconfig/kvazaar.pc" 's/^Libs.private:.*/& -lpthread/'
    grep_or_sed 'KVZ_STATIC_LIB' "$LOCALDESTDIR/lib/pkgconfig/kvazaar.pc" \
    '/^Cflags:/a Cflags.private: -DKVZ_STATIC_LIB'
    do_checkIfExist
    unset extracommands
fi

if { [[ $ffmpeg != no ]] &&
    { enabled sdl2 || ! disabled_any sdl2 autodetect; }; } ||
    mpv_enabled sdl2; then
    _check=(libSDL3.a sdl3.pc SDL3/SDL.h)
    if do_vcs "$SOURCE_REPO_SDL"; then
        # linking libmincore.a leaves some ws2_32 and crypt32 imports unbound in mpv
        grep_and_sed ' mincore\)' CMakeLists.txt 's/ mincore\)/)/'
        do_uninstall include/SDL3 lib/cmake/SDL3 "${_check[@]}"
        do_cmakeinstall -DUNIX=OFF -DSDL_TEST_LIBRARY=OFF
        do_checkIfExist
    fi

    _deps=(libSDL3.a)
    _check=(libSDL2{,main}.a sdl2-compat.pc SDL2/SDL.h)
    if do_vcs "$SOURCE_REPO_SDL2_COMPAT"; then
        _mingw_patches_sdl2compat="https://raw.githubusercontent.com/msys2/MINGW-packages/master/mingw-w64-sdl2-compat"
        # git am needs a clean tree, so apply these before the plain patches
        do_patch "$_mingw_patches_sdl2compat/0003-Enable-static-library-support-for-Windows.patch" am
        do_patch "$_mingw_patches_sdl2compat/0004-Make-static-library-really-static-for-MinGW.patch" am
        do_patch "$_mingw_patches_sdl2compat/0001-just-build-normal.patch"
        grep_and_sed 'set\(installed_targets SDL2\)' CMakeLists.txt 's/set\(installed_targets SDL2\)/set(installed_targets)/'
        do_uninstall include/SDL2 lib/cmake/SDL2 bin/sdl2-config sdl2.pc \
            libSDL2{,_test,main}.la libSDL2_test.a "${_check[@]}"
        do_cmakeinstall -DUNIX=OFF -DSDL2COMPAT_TESTS=OFF -DSDL2COMPAT_STATIC=ON
        do_checkIfExist
        unset _mingw_patches_sdl2compat
    fi
fi

_check=(libdvdread.a dvdread.pc)
if { { [[ $ffmpeg != no ]] && enabled_any libdvdread libdvdnav; } ||
    mpv_enabled dvdnav; } &&
    do_vcs "$SOURCE_REPO_LIBDVDREAD" dvdread; then
    do_uninstall include/dvdread "${_check[@]}"
    do_mesoninstall
    do_checkIfExist
fi
# [[ -f $LOCALDESTDIR/lib/pkgconfig/dvdread.pc ]] &&
#     grep_or_sed "Libs.private" "$LOCALDESTDIR"/lib/pkgconfig/dvdread.pc \
#         "/Libs:/ a\Libs.private: -ldl -lpsapi"

_check=(libdvdnav.a dvdnav.pc)
_deps=(libdvdread.a)
if { { [[ $ffmpeg != no ]] && enabled libdvdnav; } ||
    mpv_enabled dvdnav; } &&
    do_vcs "$SOURCE_REPO_LIBDVDNAV" dvdnav; then
    do_uninstall include/dvdnav "${_check[@]}"
    do_mesoninstall
    do_checkIfExist
fi

if { [[ $ffmpeg != no ]] && enabled_any gcrypt libbluray; } ||
    ! mpv_disabled libbluray; then
    do_pacman_install libgcrypt
    grep_or_sed ws2_32 "$MINGW_PREFIX/bin/libgcrypt-config" 's;-lgpg-error;& -lws2_32;'
    grep_or_sed ws2_32 "$MINGW_PREFIX/bin/gpg-error-config" 's;-lgpg-error;& -lws2_32;'
fi

if { [[ $ffmpeg != no ]] && enabled libbluray; } || ! mpv_disabled libbluray; then
    _check=(bin-video/libaacs.dll libaacs.{{,l}a,pc} libaacs/aacs.h)
    if do_vcs "$SOURCE_REPO_LIBAACS"; then
        do_pacman_install -m bison flex
        sed -ri 's;bin_PROGRAMS.*;bin_PROGRAMS = ;' Makefile.am
        do_autoreconf
        do_uninstall "${_check[@]}" include/libaacs
        GPGRT_CONFIG="$(which gpgrt-config) --static" \
            do_separate_confmakeinstall video --enable-shared --with-libgcrypt-prefix="$MINGW_PREFIX"
        mv -f "$LOCALDESTDIR/bin/libaacs-0.dll" "$LOCALDESTDIR/bin-video/libaacs.dll"
        rm -f "$LOCALDESTDIR/bin-video/${MINGW_CHOST}-aacs_info.exe"
        do_checkIfExist
    fi

    _check=(bin-video/libbdplus.dll libbdplus.{{,l}a,pc} libbdplus/bdplus.h)
    if do_vcs "$SOURCE_REPO_LIBBDPLUS"; then
        sed -ri 's;noinst_PROGRAMS.*;noinst_PROGRAMS = ;' Makefile.am
        do_autoreconf
        do_uninstall "${_check[@]}" include/libbdplus
        do_separate_confmakeinstall video --enable-shared
        mv -f "$LOCALDESTDIR/bin/libbdplus-0.dll" "$LOCALDESTDIR/bin-video/libbdplus.dll"
        do_checkIfExist
    fi
fi

_check=(libbluray.{a,pc})
[[ $standalone = y ]] && _check+=(bin/bd_{info,list_titles,splice}.exe)
if { { [[ $ffmpeg != no ]] && enabled libbluray; } || ! mpv_disabled libbluray; } &&
    do_vcs "$SOURCE_REPO_LIBBLURAY"; then
    [[ -f contrib/libudfread/.git ]] || do_git_submodule
    do_uninstall include/libbluray share/java "${_check[@]}" libbluray.la
    sed -i 's|__declspec(dllexport)||g' jni/win32/jni_md.h
    extracommands=()
    [[ $standalone = y ]] || extracommands+=(-Denable_tools=false)
    log javahome get_java_home
    OLD_PATH=$PATH
    if [[ -n $JAVA_HOME ]]; then
        if [[ ! -f /opt/apache-ant/bin/ant ]] ; then
            apache_ant_ver=$(clean_html_index "https://www.apache.org/dist/ant/binaries/")
            apache_ant_ver=$(get_last_version "$apache_ant_ver" "apache-ant" "1\.\d+\.\d+")
            if do_wget -r -c \
                "https://www.apache.org/dist/ant/binaries/apache-ant-${apache_ant_ver:-1.10.6}-bin.zip" \
                apache-ant.zip; then
                rm -rf /opt/apache-ant
                mv apache-ant /opt/apache-ant
            fi
        fi
        PATH=/opt/apache-ant/bin:$JAVA_HOME/bin:$PATH
        log ant-diagnostics ant -diagnostics
        export JDK_HOME=''
        export JAVA_HOME
    else
        extracommands+=(-Dbdj_jar=disabled)
    fi
    if ! enabled libxml2; then
        extracommands+=(-Dlibxml2=disabled)
    fi
    do_mesoninstall -Dfontconfig=disabled -Dfreetype=disabled "${extracommands[@]}"
    do_checkIfExist
    PATH=$OLD_PATH
    unset extracommands JDK_HOME JAVA_HOME OLD_PATH
fi

_check=(libxavs.a xavs.{h,pc})
if [[ $ffmpeg != no ]] && enabled libxavs && do_pkgConfig "xavs = 0.1." "0.1" &&
    do_vcs "$SOURCE_REPO_XAVS"; then
    do_pacman_install yasm
    do_patch "https://github.com/Distrotech/xavs/pull/1.patch" am
    [[ -f libxavs.a ]] && log "distclean" make distclean
    do_uninstall "${_check[@]}"
    sed -i 's|"NUL"|"/dev/null"|g' configure
    do_configure
    do_make libxavs.a
    for _file in xavs.h libxavs.a xavs.pc; do do_install "$_file"; done
    do_checkIfExist
    unset _file
fi

_check=(libxavs2.a xavs2_config.h xavs2.{h,pc})
[[ $standalone = y ]] && _check+=(bin-video/xavs2.exe)
if { [[ $avs2 != n ]] || { [[ $ffmpeg != no ]] && enabled libxavs2; }; } &&
    do_vcs "$SOURCE_REPO_XAVS2"; then
    do_patch "https://github.com/pkuvcl/xavs2/compare/master...1480c1:xavs2:gcc14/pointerconversion.patch" am
    cd_safe build/linux
    [[ -f config.mak ]] && log "distclean" make distclean
    do_uninstall all "${_check[@]}"
    extracommands=()
    [[ $standalone = y ]] || extracommands+=(--disable-cli)
    do_configure --bindir="$LOCALDESTDIR"/bin-video --enable-static --enable-strip "${extracommands[@]}"
    do_makeinstall
    do_checkIfExist
    unset extracommands
fi

_check=(libdavs2.a davs2_config.h davs2.{h,pc})
[[ $standalone = y ]] && _check+=(bin-video/davs2.exe)
davs2_repo=$SOURCE_REPO_DAVS
extracommands=()
[[ $standalone = y ]] || extracommands+=(--disable-cli)
if [[ $avs2 = 10bit ]]; then
    davs2_repo=$SOURCE_REPO_DAVS10bit
    extracommands+=(--bit-depth=10)
fi
if { [[ $avs2 != n ]] || { [[ $ffmpeg != no ]] && enabled libdavs2; }; } &&
    do_vcs "$davs2_repo"; then
    cd_safe build/linux
    [[ -f config.mak ]] && log "distclean" make distclean
    do_uninstall all "${_check[@]}"
    do_configure --bindir="$LOCALDESTDIR"/bin-video --enable-strip "${extracommands[@]}"
    do_makeinstall
    do_checkIfExist
fi
unset davs2_repo extracommands

_check=(libuavs3d.a uavs3d.{h,pc})
[[ $standalone = y ]] && _check+=(bin-video/uavs3dec.exe)
if [[ $ffmpeg != no ]] && enabled libuavs3d &&
    do_vcs "$SOURCE_REPO_UAVS3D"; then
    do_cmakeinstall -DCOMPILE_10BIT=ON # 10bit lib supports both 8 and 10 bits
    [[ $standalone = y ]] && do_install uavs3dec.exe bin-video/
    do_checkIfExist
fi

_check=(liblcevc_dec_api.a lcevc_dec.pc LCEVC/lcevc_dec.h)
if [[ $ffmpeg != no ]] && enabled liblcevc-dec &&
    do_vcs "$SOURCE_REPO_LCEVCDEC"; then
    if [[ $CC =~ clang ]]; then
        grep_or_sed errno.h src/common/include/LCEVC/common/detail/threads_win32.h \
            '/common\/platform\.h/ a\#include <errno.h>'
        grep_or_sed cstdlib src/api_utility/src/picture_layout.cpp '/<cassert>/ a\#include <cstdlib>'
    fi
    do_uninstall include/LCEVC "${_check[@]}"
    do_cmakeinstall -DVN_SDK_{TRACING,METRICS,DIAGNOSTICS_ASYNC}=OFF
    do_checkIfExist
fi

_check=(libdovi.a libdovi/rpu_parser.h dovi.pc bin-video/dovi_tool.exe)
if [[ $dovitool = y ]] &&
    do_vcs "$SOURCE_REPO_DOVI_TOOL"; then
    do_uninstall "${_check[@]}" include/libdovi bin-video/dovi.dll dovi.def dovi.dll.a
    do_rust
    do_install "target/$CARCH-pc-windows-gnu$rust_target_suffix/release/dovi_tool.exe" bin-video/
    cd_safe dolby_vision
    do_rustcinstall --bindir="$LOCALDESTDIR"/bin-video/ --library-type=staticlib
    do_checkIfExist
fi

_check=(bin-video/hdr10plus_tool.exe)
if [[ $hdr10plustool = y ]] &&
    do_vcs "$SOURCE_REPO_HDR10PLUS_TOOL"; then
    do_uninstall "${_check[@]}"
    do_rust
    do_install "target/$CARCH-pc-windows-gnu$rust_target_suffix/release/hdr10plus_tool.exe" bin-video/
    do_checkIfExist
fi

if [[ $mediainfo = y ]]; then
    [[ $curl = openssl ]] && hide_libressl
    _check=(libzen.{a,pc})
    if do_vcs "$SOURCE_REPO_LIBZEN" libzen; then
        do_uninstall include/ZenLib bin-global/libzen-config \
            "${_check[@]}" libzen.la lib/cmake/zenlib
        CC="${CC##ccache }" CXX="${CXX##ccache }" \
            do_cmakeinstall Project/CMake
        do_checkIfExist
    fi
    fix_cmake_crap_exports "$LOCALDESTDIR/lib/cmake/zenlib"

    do_cmake_targets_error_to_warning CURL
    _check=(libmediainfo.{a,pc})
    _deps=(lib{zen,curl}.a)
    if do_vcs "$SOURCE_REPO_LIBMEDIAINFO" libmediainfo; then
        do_uninstall include/MediaInfo{,DLL} bin-global/libmediainfo-config \
            "${_check[@]}" libmediainfo.la lib/cmake/mediainfolib
        grep_and_sed ',0[1-9]' Source/MediaInfoDLL/MediaInfoDLL.rc \
            's;,0+([1-9]);,\1;g'
        CC="${CC##ccache }" CXX="${CXX##ccache }" \
        CFLAGS+=" $($PKG_CONFIG --cflags libzen)" \
        LDFLAGS+=" $($PKG_CONFIG --cflags --libs libzen)" \
            do_cmakeinstall Project/CMake -DBUILD_ZLIB=off -DBUILD_ZENLIB=off
        do_checkIfExist
    fi
    fix_cmake_crap_exports "$LOCALDESTDIR/lib/cmake/mediainfolib"

    _check=(bin-video/mediainfo.exe)
    _deps=(libmediainfo.a)
    if do_vcs "$SOURCE_REPO_MEDIAINFO" mediainfo; then
        cd_safe Project/GNU/CLI
        do_autogen
        do_uninstall "${_check[@]}"
        [[ -f Makefile ]] && log distclean make distclean
        do_configure --disable-shared --bindir="$LOCALDESTDIR/bin-video" \
            --enable-staticlibs
        do_makeinstall
        do_checkIfExist
    fi
    [[ $curl = openssl ]] && hide_libressl -R
fi

if [[ $ffmpeg != no ]] && enabled libvidstab; then
    do_pacman_install omp
    _check=(libvidstab.a vidstab.pc)
    if do_vcs "$SOURCE_REPO_VIDSTAB" vidstab; then
        do_uninstall include/vid.stab "${_check[@]}"
        do_cmakeinstall
        do_checkIfExist
    fi
fi

_check=(libzvbi.{,l}a zvbi-0.2.pc libzvbi.h)
if [[ $ffmpeg != no ]] && enabled libzvbi &&
    do_vcs "$SOURCE_REPO_ZVBI"; then
    do_uninstall "${_check[@]}" zvbi-0.2.pc
    do_autoreconf
    do_separate_conf --disable-{dvb,bktr,examples,nls,proxy,tests} --without-doxygen
    cd_safe src
    do_makeinstall
    cd_safe ..
    log pkgconfig make SUBDIRS=. install
    do_checkIfExist
fi

if [[ $ffmpeg != no ]] && enabled_any frei0r ladspa; then
    _check=(frei0r.{pc,h})
    if do_vcs "$SOURCE_REPO_FREI0R"; then
        do_uninstall lib/frei0r-1 "${_check[@]}"
        do_pacman_install gavl
        do_cmakeinstall -DBUILD_TESTING=OFF -DWITHOUT_OPENCV=on -DWITHOUT_CAIRO=on
        do_checkIfExist
    fi
fi

_check=(DeckLinkAPI.h DeckLinkAPIVersion.h DeckLinkAPI_i.c)
if [[ $ffmpeg != no ]] && enabled decklink &&
    do_vcs "$SOURCE_REPO_DECKLINK"; then
    do_makeinstall PREFIX="$LOCALDESTDIR"
    do_checkIfExist
fi

_check=(libklvanc.a libklvanc/vanc.h)
if [[ $ffmpeg != no ]] && enabled libklvanc &&
    do_vcs "$SOURCE_REPO_LIBKLVANC"; then
    do_uninstall include/libklvanc "${_check[@]}"
    sed -i "/subdir('tools')/d" meson.build
    do_mesoninstall
    do_checkIfExist
fi

_check=(libvpl.a vpl.pc)
if [[ $ffmpeg != no ]] && enabled libvpl &&
    do_vcs "$SOURCE_REPO_LIBVPL" libvpl; then
    do_uninstall include/vpl "${_check[@]}"
    do_cmakeinstall -DUNIX=OFF
    do_checkIfExist
fi

_check=(libva{,_win32}.a libva{,-win32}.pc va/va.h)
if [[ $ffmpeg != no ]] && enabled vaapi &&
    do_vcs "$SOURCE_REPO_LIBVA"; then
    do_uninstall include/va "${_check[@]}"
    sed -i 's/= shared_library(/= library(/' va/meson.build
    do_mesoninstall -Dwith_win32=yes -Denable_docs=false
    do_checkIfExist
fi

_check=(libgpac_static.a bin-video/{MP4Box,gpac}.exe)
if [[ $mp4box = y ]] && do_vcs "$SOURCE_REPO_GPAC"; then
    do_uninstall include/gpac "${_check[@]}"
    git grep -PIl "\xC2\xA0" | xargs -r sed -i 's/\xC2\xA0/ /g'
    # Disable passing rpath to the linker, as it's a no-op with ld, but an error with lld
    find . -name "Makefile" -exec grep -q rpath {} \; -exec sed -i '/^LINKFLAGS.*-rpath/s/^/#/' {} +
    LIBRARY_PATH="$(cygpath -pm "$LOCALDESTDIR/lib:$MINGW_PREFIX/lib")" \
        do_separate_conf --static-bin --static-build --static-modules
    do_make
    log "install" make install-lib
    do_install bin/gcc/MP4Box.exe bin/gcc/gpac.exe bin-video/
    do_checkIfExist
fi

_check=(SvtHevcEnc.pc libSvtHevcEnc.a svt-hevc/EbApi.h)
extracommands=(-DBUILD_APP=OFF)
if [[ $standalone = y || $svthevc = y ]]; then
    _check+=(bin-video/SvtHevcEncApp.exe)
    extracommands=(-DBUILD_APP=ON)
fi
if { [[ $svthevc = y ]] || enabled libsvthevc; } &&
    do_vcs "$SOURCE_REPO_SVTHEVC"; then
    do_uninstall "${_check[@]}" include/svt-hevc
    do_cmakeinstall video -DUNIX=OFF "${extracommands[@]}"
    do_checkIfExist
fi
unset extracommands

_check=(libSvtVp9Enc.a SvtVp9Enc.pc)
extracommands=(-DBUILD_APP=OFF)
if [[ $standalone = y || $svtvp9 = y ]]; then
    _check+=(bin-video/SvtVp9EncApp.exe)
    extracommands=(-DBUILD_APP=ON)
fi
if { [[ $svtvp9 = y ]] || enabled libsvtvp9; } &&
    do_vcs "$SOURCE_REPO_SVTVP9"; then
    do_uninstall include/svt-vp9 "${_check[@]}" include/svt-vp9
    do_cmakeinstall video -DUNIX=OFF "${extracommands[@]}"
    do_checkIfExist
fi
unset extracommands

_check=(xvc.pc xvc{enc,dec}.h libxvc{enc,dec}.a bin-video/xvc{enc,dec}.exe)
if [[ $xvc == y ]] &&
    do_vcs "$SOURCE_REPO_XVC"; then
    do_patch "https://github.com/divideon/xvc/compare/master...1480c1:xvc:stdint.patch" am
    do_uninstall "${_check[@]}"
    do_cmakeinstall video -DBUILD_TESTS=OFF -DENABLE_ASSERTIONS=OFF
    do_checkIfExist
fi

if [[ $x264 != no ]] ||
    { [[ $ffmpeg != no ]] && enabled libx264; }; then
    _check=(libx264.a x264.pc x264{,_config}.h)
    [[ $standalone = y || $av1an = y ]] && _check+=(bin-video/x264.exe)
    _bitdepth=$(get_api_version x264_config.h BIT_DEPTH)
    if do_vcs "$SOURCE_REPO_X264" ||
        [[ $x264 = o8   && $_bitdepth =~ (0|10) ]] ||
        [[ $x264 = high && $_bitdepth =~ (0|8) ]] ||
        [[ $x264 =~ (yes|full|shared|fullv) && "$_bitdepth" != 0 ]]; then

        extracommands=("--host=$MINGW_CHOST" "--prefix=$LOCALDESTDIR"
            "--bindir=$LOCALDESTDIR/bin-video")

        # light ffmpeg build
        old_PKG_CONFIG_PATH=$PKG_CONFIG_PATH
        PKG_CONFIG_PATH=$LOCALDESTDIR/opt/lightffmpeg/lib/pkgconfig:$LOCALDESTDIR/opt/lightffmpeg/share/pkgconfig:$MINGW_PREFIX/lib/pkgconfig:$MINGW_PREFIX/share/pkgconfig
        unset_extra_script
        if [[ $standalone = y || $av1an = y ]] && [[ $x264 =~ (full|fullv) ]]; then
            _check=("$LOCALDESTDIR"/opt/lightffmpeg/lib/pkgconfig/libav{codec,format}.pc)
            do_vcs "$ffmpegPath" ffmpeg
            do_uninstall "$LOCALDESTDIR"/opt/lightffmpeg
            [[ -f config.mak ]] && log "distclean" make distclean
            create_build_dir light
            if [[ $x264 = fullv ]]; then
                mapfile -t audio_codecs < <(
                    sed -n '/audio codecs/,/external libraries/p' ../libavcodec/allcodecs.c |
                    sed -n 's/^[^#]*extern.* *ff_\([^ ]*\)_decoder;/\1/p')
                config_path=.. LDFLAGS+=" -L$MINGW_PREFIX/lib" \
                    do_configure "${FFMPEG_BASE_OPTS[@]}" \
                    --prefix="$LOCALDESTDIR/opt/lightffmpeg" \
                    --disable-{programs,devices,filters,encoders,muxers,debug,sdl2,network,protocols,doc} \
                    --enable-protocol=file,pipe \
                    --disable-decoder="$(IFS=, ; echo "${audio_codecs[*]}")" --enable-gpl \
                    --disable-bsf=aac_adtstoasc,text2movsub,noise,dca_core,mov2textsub,mp3_header_decompress \
                    --disable-autodetect --enable-{lzma,bzlib,zlib}
                unset audio_codecs
            else
                config_path=.. LDFLAGS+=" -L$MINGW_PREFIX/lib" \
                    do_configure "${FFMPEG_BASE_OPTS[@]}" \
                    --prefix="$LOCALDESTDIR/opt/lightffmpeg" \
                    --disable-{programs,devices,filters,encoders,muxers,debug,sdl2,doc} --enable-gpl
            fi
            do_makeinstall
            files_exist "${_check[@]}" && touch "build_successful${bits}_light"
            unset_extra_script

            _deps=("$zlib_dir"/lib/libz.a)
            _check=("$LOCALDESTDIR"/opt/lightffmpeg/lib/pkgconfig/ffms2.pc bin-video/ffmsindex.exe)
            if do_vcs "$SOURCE_REPO_FFMS2"; then
                do_uninstall "${_check[@]}"
                sed -i 's/Cflags.*/& -DFFMS_STATIC/' ffms2.pc.in
                mkdir -p src/config
                do_autoreconf
                do_separate_confmakeinstall video --prefix="$LOCALDESTDIR/opt/lightffmpeg" --with-zlib="$zlib_dir"
                do_checkIfExist
            fi
            cd_safe "$LOCALBUILDDIR"/x264-git
        else
            extracommands+=(--disable-lavf --disable-ffms)
        fi

        if [[ $standalone = y || $av1an = y ]]; then
            # needed by the Vimeo fork of l-smash
            _check=("$LOCALDESTDIR"/opt/lightffmpeg/{lib/libobuparse.a,include/obuparse.h})
            if do_vcs "$SOURCE_REPO_OBUPARSE"; then
                do_uninstall "${_check[@]}"
                do_make CC="$CC" libobuparse.a
                do_install libobuparse.a "$LOCALDESTDIR/opt/lightffmpeg/lib/"
                do_install obuparse.h "$LOCALDESTDIR/opt/lightffmpeg/include/"
                do_checkIfExist
            fi

            _deps=("$LOCALDESTDIR/opt/lightffmpeg/lib/libobuparse.a")
            _check=("$LOCALDESTDIR/opt/lightffmpeg/lib/pkgconfig/liblsmash.pc")
            if do_vcs "$SOURCE_REPO_LIBLSMASH" liblsmash; then
                [[ -f config.mak ]] && log "distclean" make distclean
                do_uninstall "${_check[@]}"
                create_build_dir
                log configure ../configure --prefix="$LOCALDESTDIR/opt/lightffmpeg" \
                    --extra-cflags="-I$LOCALDESTDIR/opt/lightffmpeg/include" \
                    --extra-ldflags="-L$LOCALDESTDIR/opt/lightffmpeg/lib"
                do_make install-lib
                do_checkIfExist
            fi
            cd_safe "$LOCALBUILDDIR"/x264-git
        else
            extracommands+=(--disable-cli)
        fi

        _check=(x264.pc x264{,_config}.h)
        [[ $standalone = y || $av1an = y ]] && _check+=(bin-video/x264.exe)
        [[ -f config.h ]] && log "distclean" make distclean

        x264_build=$(grep ' X264_BUILD ' x264.h | cut -d' ' -f3)
        if [[ $x264 = shared ]]; then
            extracommands+=(--enable-shared)
            _check+=(libx264.dll.a bin-video/libx264-"${x264_build}".dll)
        else
            extracommands+=(--enable-static)
            _check+=(libx264.a)
        fi

        case $x264 in
        high) extracommands+=("--bit-depth=10") ;;
        o8) extracommands+=("--bit-depth=8") ;;
        *) extracommands+=("--bit-depth=all") ;;
        esac

        do_uninstall "${_check[@]}"
        check_custom_patches
        create_build_dir
        extra_script pre configure
        PKGCONFIG="$PKG_CONFIG" CFLAGS="${CFLAGS// -O2 / }" \
            log configure ../configure "${extracommands[@]}"
        extra_script post configure
        do_make
        do_makeinstall
        do_checkIfExist
        PKG_CONFIG_PATH=$old_PKG_CONFIG_PATH
        unset extracommands x264_build old_PKG_CONFIG_PATH
    fi
    unset _bitdepth
else
    pc_exists x264 || do_removeOption --enable-libx264
fi

_check=(libx265.a x265.pc x265{,_config}.h)
[[ $standalone = y || $av1an = y ]] && _check+=(bin-video/x265.exe)
if { [[ $x265 != n ]] || { [[ $ffmpeg != no ]] && enabled libx265; }; } &&
    do_vcs "$SOURCE_REPO_X265"; then
    grep_and_sed CMAKE_CXX_IMPLICIT_LINK_LIBRARIES source/CMakeLists.txt 's|\$\{CMAKE_CXX_IMPLICIT_LINK_LIBRARIES\}||g'
    grep_or_sed cstdint source/dynamicHDR10/json11/json11.cpp "/cstdlib/ i\#include <cstdint>"
    do_uninstall libx265{_main10,_main12}.a bin-video/libx265_main{10,12}.dll "${_check[@]}"
    build_x265() {
        create_build_dir
        local build_root=$PWD
        mkdir -p {8,10,12}bit

    do_x265_cmake() {
        do_print_progress "Building $1" && shift 1
        extra_script pre cmake
        log "cmake" cmake "$(get_first_subdir -f)/source" -G Ninja \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
        -DCMAKE_INSTALL_PREFIX="$LOCALDESTDIR" -DBIN_INSTALL_DIR="$LOCALDESTDIR/bin-video" \
        -DENABLE_SHARED=OFF -DENABLE_CLI=OFF -DHIGH_BIT_DEPTH=ON \
        -DENABLE_HDR10_PLUS=ON -DCMAKE_CXX_COMPILER="$LOCALDESTDIR/bin/${CXX#ccache }.bat" \
        -DCMAKE_TOOLCHAIN_FILE="$LOCALDESTDIR/etc/toolchain.cmake" "$@"
        extra_script post cmake
        do_ninja
    }
    [[ $standalone = y || $av1an = y ]] && cli=-DENABLE_CLI=ON

    if [[ $x265 =~ (o12|s|y|n) ]]; then
        cd_safe "$build_root/12bit"
        if [[ $x265 = s ]]; then
            do_x265_cmake "shared 12-bit lib" -DENABLE_SHARED=ON -DMAIN12=ON
            do_install libx265.dll bin-video/libx265_main12.dll
            _check+=(bin-video/libx265_main12.dll)
        elif [[ $x265 = o12 ]]; then
            do_x265_cmake "12-bit lib/bin" $cli -DMAIN12=ON
        else
            do_x265_cmake "12-bit lib for multilib" -DEXPORT_C_API=OFF -DMAIN12=ON
            cp libx265.a ../8bit/libx265_main12.a
        fi
    fi

    if [[ $x265 =~ (o10|s|y|n) ]]; then
        cd_safe "$build_root/10bit"
        if [[ $x265 = s ]]; then
            do_x265_cmake "shared 10-bit lib" -DENABLE_SHARED=ON
            do_install libx265.dll bin-video/libx265_main10.dll
            _check+=(bin-video/libx265_main10.dll)
        elif [[ $x265 = o10 ]]; then
            do_x265_cmake "10-bit lib/bin" $cli
        else
            do_x265_cmake "10-bit lib for multilib" -DEXPORT_C_API=OFF
            cp libx265.a ../8bit/libx265_main10.a
        fi
    fi

    if [[ $x265 =~ (o8|s|y|n) ]]; then
        cd_safe "$build_root/8bit"
        if [[ $x265 = s || $x265 = o8 ]]; then
            do_x265_cmake "8-bit lib/bin" $cli -DHIGH_BIT_DEPTH=OFF
        else
            do_x265_cmake "multilib lib/bin" -DEXTRA_LIB="x265_main10.a;x265_main12.a" \
                -DEXTRA_LINK_FLAGS=-L. $cli -DHIGH_BIT_DEPTH=OFF -DLINKED_{10,12}BIT=ON
            mv libx265.a libx265_main.a
            ar -M <<EOF
CREATE libx265.a
ADDLIB libx265_main.a
ADDLIB libx265_main10.a
ADDLIB libx265_main12.a
SAVE
END
EOF
        fi
    fi
    }
    build_x265
    cpuCount=1 log "install" ninja install
    do_checkIfExist
    unset cli
else
    pc_exists x265 || do_removeOption "--enable-libx265"
fi
pc_exists x265 && sed -i 's|-lmingwex||g' "$(file_installed x265.pc)"

_check=(libxvidcore.a xvid.h)
[[ $standalone = y ]] && _check+=(bin-video/xvid_encraw.exe)
if enabled libxvid && do_vcs "$SOURCE_REPO_XVID"; then
    do_pacman_install yasm
    do_patch "https://github.com/m-ab-s/xvid/compare/lighde.patch" am
    do_patch "https://github.com/m-ab-s/xvid/compare/mabs.patch" am
    do_pacman_remove xvidcore
    do_uninstall bin-video/{libxvidcore.dll,xvid_encraw.exe} "${_check[@]}"
    cd_safe xvidcore/build/generic
    log "bootstrap" ./bootstrap.sh
    do_configure
    do_make
    do_install ../../src/xvid.h include/
    do_install '=build/libxvidcore.a' libxvidcore.a
    if [[ $standalone = y ]]; then
        do_install '=build/libxvidcore.dll' bin-video/
        cd_safe ../../examples
        do_make xvid_encraw
        do_install xvid_encraw.exe bin-video/
    fi
    do_checkIfExist
fi

_check=(ffnvcodec.pc ffnvcodec/nvEncodeAPI.h)
if [[ $ffmpeg != no ]] && { enabled ffnvcodec ||
    ! disabled_any ffnvcodec autodetect || ! mpv_disabled cuda-hwaccel; } &&
    do_vcs "$SOURCE_REPO_FFNVCODEC" ffnvcodec; then
    do_makeinstall PREFIX="$LOCALDESTDIR"
    do_checkIfExist
fi

if enabled libsrt; then
    do_pacman_install openssl
    _check=(libsrt.a srt.pc srt/srt.h)
    [[ $standalone = y ]] && _check+=(bin-video/srt-{live,file}-transmit.exe)
    if do_vcs "$SOURCE_REPO_SRT"; then
        hide_libressl
        extracommands=()
        [[ $standalone = y ]] || extracommands+=(-DENABLE_APPS=OFF)
        do_cmakeinstall video -DENABLE_SHARED=off -DENABLE_SUFLIP=off \
            -DENABLE_EXAMPLES=off -DUSE_OPENSSL_PC=on -DUSE_STATIC_LIBSTDCXX=ON "${extracommands[@]}"
        hide_libressl -R
        do_checkIfExist
        unset extracommands
    fi
fi

if enabled librist; then
    _check=(libcjson.{a,pc} cjson/cJSON.h)
    if do_vcs "$SOURCE_REPO_CJSON"; then
        do_pacman_remove cjson
        do_uninstall include/cjson lib/cmake/cJSON "${_check[@]}"
        do_cmakeinstall -DENABLE_{CJSON_TEST,CUSTOM_COMPILER_FLAGS}=OFF
        do_checkIfExist
    fi

    _check=(librist.{a,pc} librist/librist.h)
    [[ $standalone = y ]] && _check+=(bin-global/rist{sender,receiver,2rist,srppasswd}.exe)
    if do_vcs "$SOURCE_REPO_LIBRIST"; then
        do_uninstall include/librist "${_check[@]}"
        extracommands=("-Dbuiltin_cjson=false")
        [[ $standalone = y ]] || extracommands+=("-Dbuilt_tools=false")
        do_mesoninstall global -Dhave_mingw_pthreads=true -Dtest=false "${extracommands[@]}"
        do_checkIfExist
        unset extracommands
    fi
fi

_vapoursynth_install() {
    _vsver=82
    _vspyver=312

    _check=(vapoursynth.pc vapoursynth/{VS{Constants4,Helper4,Script4},VapourSynth4}.h)
    if pc_exists "vapoursynth = $_vsver" && files_exist "${_check[@]}"; then
        do_print_status "vapoursynth R$_vsver" "$green" "Up-to-date"
    elif do_wget "https://github.com/vapoursynth/vapoursynth/releases/download/R$_vsver/VapourSynth64-Portable-R$_vsver.zip"; then
        do_uninstall include/vapoursynth "${_check[@]}"

        # FFmpeg and mpv load VSScript at runtime and only need build metadata here.
        log "7z" 7z e -y -aoa wheel/vapoursynth-$_vsver-cp$_vspyver-abi3-win_amd64.whl \
            'vapoursynth/include/*.h' vapoursynth/pkgconfig/vapoursynth.pc
        do_install VSConstants4.h VSHelper4.h VSScript4.h VSVulkan4.h VapourSynth4.h include/vapoursynth/
        sed -i \
            -e 's|^prefix=.*|prefix=${pcfiledir}/../..|' \
            -e 's|^includedir=.*|includedir=${prefix}/include/vapoursynth|' \
            vapoursynth.pc
        do_install vapoursynth.pc lib/pkgconfig/
        do_checkIfExist
    fi
    unset _vspyver _vsver
    return 0
}
if ! { { ! mpv_disabled vapoursynth || enabled vapoursynth; } && _vapoursynth_install; }; then
    mpv_disable vapoursynth
    do_removeOption --enable-vapoursynth
fi

if [[ $av1an = y ]]; then
    if [[ $ffmpeg = no ]] &&
        [[ ! -f "$LOCALDESTDIR"/bin-video/ffmpeg.exe && ! -f "$LOCALDESTDIR"/bin-video/ffprobe.exe ]]; then
        do_simple_print "${orange}Av1an requires both ffmpeg.exe and ffprobe.exe to run.${reset}"
        do_simple_print "${orange}Consider enabling ffmpeg in media-autobuild_suite.ini"'!'"${reset}"
    fi

    _check=(bin-video/av1an.exe)
    if do_vcs "$SOURCE_REPO_AV1AN"; then
        do_uninstall "${_check[@]}"
        do_rust
        do_install "target/$CARCH-pc-windows-gnu$rust_target_suffix/release/av1an.exe" bin-video/
        do_checkIfExist
    fi
fi

if [[ $ffmpeg != no ]] && enabled liblensfun; then
    do_pacman_install glib2
    grep_or_sed liconv "$MINGW_PREFIX/lib/pkgconfig/glib-2.0.pc" 's;-lintl;& -liconv;g'
    _check=(liblensfun.a lensfun.pc lensfun/lensfun.h)
    if do_vcs "$SOURCE_REPO_LENSFUN"; then
        do_patch "https://github.com/m-ab-s/mabs-patches/raw/master/lensfun/0001-CMake-exclude-mingw-w64-from-some-msvc-exclusive-thi.patch" am
        do_patch "https://github.com/m-ab-s/mabs-patches/raw/master/lensfun/0002-CMake-don-t-add-glib2-s-includes-as-SYSTEM-dirs.patch" am
        do_uninstall "bin-video/lensfun" "${_check[@]}"
        CFLAGS+=" -DGLIB_STATIC_COMPILATION" CXXFLAGS+=" -DGLIB_STATIC_COMPILATION" \
            do_cmakeinstall -DBUILD_STATIC=on -DBUILD_{TESTS,LENSTOOL,DOC}=off \
            -DINSTALL_HELPER_SCRIPTS=off -DCMAKE_INSTALL_DATAROOTDIR="$LOCALDESTDIR/bin-video" \
            -DINSTALL_PYTHON_MODULE=OFF
        do_checkIfExist
    fi
fi

_check=(bin-video/uvg266.exe libuvg266.a uvg266.pc uvg266/uvg266.h)
if [[ $uvg266 = y ]] &&
    do_vcs "$SOURCE_REPO_UVG266"; then
    do_uninstall include/uvg266 "${_check[@]}"
    grep_or_sed __MINGW32__ src/uvg266.h 's;UVG_STATIC_LIB.*;& || defined(__MINGW32__);'
    # -DBUILD_SHARED_LIBS is now ignored, have to set it manually
    do_cmakeinstall video -DUVG_BUILD_TESTS=OFF -DUVG_BUILD_SHARED=OFF -DUVG_BUILD_STATIC=on
    do_checkIfExist
fi

_check=(nlohmann/json.hpp nlohmann_json.pc)
if { [[ $vvenc = y ]] || { [[ $ffmpeg != no ]] && enabled libvvenc; }; } &&
    do_vcs "$SOURCE_REPO_NLOHMANN_JSON" nlohmann-json; then
    do_pacman_remove nlohmann-json
    do_uninstall include/nlohmann share/cmake/nlohmann_json "${_check[@]}"
    do_cmakeinstall -DJSON_BuildTests=OFF -DJSON_Install=ON
    do_checkIfExist
fi

_check=(libvvenc.{a,pc}
    lib/cmake/vvenc/vvencConfig.cmake
    vvenc/vvenc.h)
if [[ $standalone = y || $vvenc = y ]]; then
    extracommands=(-DVVENC_LIBRARY_ONLY=OFF -DVVENC_INSTALL_FULLFEATURE_APP=ON)
    _check+=(bin-video/vvenc{,FF}app.exe)
else
    extracommands=(-DVVENC_LIBRARY_ONLY=ON -DVVENC_INSTALL_FULLFEATURE_APP=OFF)
fi
if [[ $vvenc = y ]] ||
    { [[ $ffmpeg != no ]] && enabled libvvenc; } &&
    do_vcs "$SOURCE_REPO_LIBVVENC"; then
    do_uninstall include/vvenc lib/cmake/vvenc "${_check[@]}"
    do_cmakeinstall video -DVVENC_ENABLE_LINK_TIME_OPT=OFF -DVVENC_ENABLE_THIRDPARTY_JSON=SYSTEM "${extracommands[@]}"
    do_checkIfExist
else
    pc_exists libvvenc || do_removeOption "--enable-libvvenc"
fi
unset extracommands

_check=(libvvdec.{a,pc}
    lib/cmake/vvdec/vvdecConfig.cmake
    vvdec/vvdec.h)
if [[ $standalone = y || $vvdec = y ]]; then
    extracommands=(-DVVDEC_LIBRARY_ONLY=OFF -DVVDEC_INSTALL_VVDECAPP=ON)
    _check+=(bin-video/vvdecapp.exe)
else
    extracommands=(-DVVDEC_LIBRARY_ONLY=ON -DVVDEC_INSTALL_VVDECAPP=OFF)
fi
if [[ $vvdec = y ]] ||
    { [[ $ffmpeg != no ]] && enabled libvvdec; } &&
    do_vcs "$SOURCE_REPO_LIBVVDEC"; then
    do_uninstall include/vvdec lib/cmake/vvdec "${_check[@]}"
    do_cmakeinstall video -DVVDEC_ENABLE_LINK_TIME_OPT=OFF "${extracommands[@]}"
    do_checkIfExist
else
    pc_exists libvvdec || do_removeOption "--enable-libvvdec"
fi
unset extracommands

_check=(bin-video/xeve_app.exe xeve/xeve{,_exports}.h xeve/libxeve.a xeve.pc)
if [[ $ffmpeg != no ]] && enabled libxeve &&
    do_vcs "$SOURCE_REPO_XEVE"; then
    do_uninstall bin-video/libxeve.dll lib/libxeve.dll.a.dyn "${_check[@]}"
    sed -i 's/-Werror //' CMakeLists.txt
    do_cmakeinstall video # no way to disable shared lib building in cmake
    mv -f "$LOCALDESTDIR"/lib/libxeve.dll.a "$LOCALDESTDIR"/lib/libxeve.dll.a.dyn
    # patch the lib path to actual subdirectory it installed to
    sed -i 's|Libs: -L${libdir} -lxeve|Libs: -L${libdir}/xeve -lxeve|' "$LOCALDESTDIR"/lib/pkgconfig/xeve.pc
    do_checkIfExist
fi

_check=(bin-video/xevd_app.exe xevd/xevd{,_exports}.h xevd/libxevd.a xevd.pc)
if [[ $ffmpeg != no ]] && enabled libxevd &&
    do_vcs "$SOURCE_REPO_XEVD"; then
    do_uninstall bin-video/libxevd.dll lib/libxevd.dll.a.dyn "${_check[@]}"
    sed -i 's/-Werror //' CMakeLists.txt
    do_cmakeinstall video # no way to disable shared lib building in cmake
    mv -f "$LOCALDESTDIR"/lib/libxevd.dll.a "$LOCALDESTDIR"/lib/libxevd.dll.a.dyn
    # patch the lib path to actual subdirectory it installed to
    sed -i 's|Libs: -L${libdir} -lxevd|Libs: -L${libdir}/xevd -lxevd|' "$LOCALDESTDIR"/lib/pkgconfig/xevd.pc
    do_checkIfExist
fi

_check=(liboapv.a oapv.pc oapv/oapv.h)
[[ $standalone = y ]] && _check+=(bin-video/oapv_app_{enc,dec}.exe)
if [[ $ffmpeg != no ]] && enabled liboapv &&
    do_vcs "$SOURCE_REPO_OPENAPV"; then
    do_uninstall "${_check[@]}"
    extracommands=()
    [[ $standalone = y ]] || extracommands+=(-DOAPV_BUILD_APPS=OFF)
    do_cmakeinstall video -DOAPV_BUILD_SHARED_LIB=OFF "${extracommands[@]}"
    do_checkIfExist
    unset extracommands
fi

_check=(libopenh264.a openh264.pc wels/codec_api.h)
if [[ $ffmpeg != no ]] && enabled libopenh264 && [[ $openh264 = source ]] &&
    do_vcs "$SOURCE_REPO_OPENH264"; then
    do_pacman_remove openh264
    do_uninstall include/wels "$LOCALDESTDIR"/bin-video/libopenh264*.dll "${_check[@]}"
    do_mesoninstall video -Dtests=disabled
    do_checkIfExist
fi

_check=(avisynth/avisynth{,_c}.h
        avisynth/avs/{alignment,arch,capi,config,cpuid,minmax,posix,types,win,version}.h)
if [[ $ffmpeg != no ]] && enabled avisynth &&
    do_vcs "$SOURCE_REPO_AVISYNTH"; then
    do_uninstall "${_check[@]}"
    do_cmake -DHEADERS_ONLY=ON
    do_ninja VersionGen
    do_ninjainstall
    do_checkIfExist
fi

_check=(libzmq.{a,pc} zmq.h zmq_utils.h)
if [[ $ffmpeg != no ]] && enabled libzmq &&
    do_vcs "$SOURCE_REPO_LIBZMQ"; then
    do_pacman_remove zeromq
    do_uninstall "${_check[@]}"
    do_cmakeinstall -DUNIX=OFF -DENABLE_{DRAFTS,CLANG}=OFF -DBUILD_{SHARED,TESTS}=OFF -DWITH_{DOCS,LIBBSD}=OFF
    grep_or_sed 'ZMQ_STATIC' "$LOCALDESTDIR/lib/pkgconfig/libzmq.pc" $'/^Cflags:/a\\\nCflags.private: -DZMQ_STATIC'
    grep_or_sed pthread "$LOCALDESTDIR/lib/pkgconfig/libzmq.pc" 's/^Libs.private:.*/& -lpthread/'
    do_checkIfExist
fi

_check=(librabbitmq.pc rabbitmq-c/amqp.h)
if [[ $ffmpeg != no ]] && enabled librabbitmq &&
    do_vcs "$SOURCE_REPO_RABBITMQ"; then
    do_uninstall include/rabbitmq-c lib/cmake/rabbitmq-c amqp{,_framing,_tcp_socket}.h \
        liblibrabbitmq.4.a "${_check[@]}"
    do_cmakeinstall -DBUILD_STATIC_LIBS=ON -DBUILD_{TOOLS,EXAMPLES,TESTING,API_DOCS}=OFF -DENABLE_SSL_SUPPORT=OFF
    do_checkIfExist
fi

if { [[ $vlc = y ]] || { [[ $ffmpeg != no ]] && enabled_any vulkan libplacebo; } ||
     { [[ $mpv != n ]] && ! mpv_disabled_any vulkan libplacebo; } }; then
    _check=(share/vulkan/registry/vk.xml vulkan/vulkan.h)
    if do_vcs "$SOURCE_REPO_VULKAN_HEADERS" Vulkan-Headers; then
        do_uninstall include/{vulkan,vk_video} share/vulkan/registry share/cmake/VulkanHeaders
        # Vulkan-Headers' named modules are disabled for ccache/clang-scan-deps.
        do_cmakeinstall -DVULKAN_HEADERS_ENABLE_INSTALL=ON -DVULKAN_HEADERS_ENABLE_{MODULE,TESTS}=OFF
        do_checkIfExist
    fi

    # This static shim resolves vulkan-1.dll at runtime
    _check=(libvulkan-1.a vulkan.pc)
    _deps=(share/vulkan/registry/vk.xml vulkan/vulkan.h)
    if do_vcs "$SOURCE_REPO_VULKAN_SHIM" Vulkan-Shim-Loader; then
        rm -rf Vulkan-Headers
        cp -R "$LOCALBUILDDIR/Vulkan-Headers-git" Vulkan-Headers
        do_uninstall "${_check[@]}" libvulkan.a d3d{kmthk,ukmdt}.h lib/cmake/VulkanLoader
        do_cmakeinstall -DVULKAN_SHIM_IMPERSONATE=ON -DVULKAN_HEADERS_ENABLE_{INSTALL,MODULE,TESTS}=OFF
        do_checkIfExist
    fi
fi

# FFmpeg's swscale SPIR-V backend checks for installed SPIRV-Headers.
_check=("$LOCALDESTDIR/share/pkgconfig/SPIRV-Headers.pc" spirv/unified1/spirv.h)
if [[ $ffmpeg != no ]] && enabled vulkan &&
    do_vcs "$SOURCE_REPO_SPIRV_HEADERS"; then
    do_uninstall include/spirv
    do_cmakeinstall -DSPIRV_HEADERS_ENABLE_INSTALL=ON -DSPIRV_HEADERS_ENABLE_TESTS=OFF
    do_checkIfExist
fi

if [[ $exitearly = EE5 ]]; then
    do_simple_print -p '\n\t'"${orange}Exit due to env var MABS_EXIT_EARLY set to EE5"
    exit 0
fi

_check=(spirv-cross-c-shared.pc spirv_cross/spirv_cross_c.h)
if { [[ $mpv != n ]] ||
     { [[ $ffmpeg != no ]] && enabled libplacebo; } } &&
    do_vcs "$SOURCE_REPO_SPIRV_CROSS"; then
    do_uninstall include/spirv_cross "${_check[@]}" libspirv-cross{,-cpp,-reflect,-msl,-util}.a spirv-cross.pc \
        spirv-cross-c.pc libspirv-cross-c-shared.a
    do_cmakeinstall -DSPIRV_CROSS_CLI=OFF -DSPIRV_CROSS_ENABLE_{MSL,CPP,REFLECT,UTIL}=OFF
    printf '%s\n' 'Libs.private: -lspirv-cross-hlsl -lspirv-cross-glsl -lspirv-cross-core -lstdc++' \
        >> "$(file_installed spirv-cross-c.pc)"
    # Keep the package name expected by libplacebo and mpv, using static libraries.
    cp -f "$(file_installed spirv-cross-c.pc)" "$(file_installed spirv-cross-c-shared.pc)"
    do_checkIfExist
fi

_check=(libshaderc_combined.a shaderc.pc bin/glslc.exe shaderc/shaderc.h)
if { [[ $mpv != n ]] ||
     { [[ $ffmpeg != no ]] && enabled_any vulkan libplacebo; } } &&
    do_vcs "$SOURCE_REPO_SHADERC"; then
    do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/shaderc/0001-third_party-set-INSTALL-variables-as-cache.patch" am
    do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/shaderc/0002-shaderc_util-add-install.patch" am
    do_patch "https://github.com/google/shaderc/pull/1592.patch" am
    do_uninstall "${_check[@]}" include/shaderc include/libshaderc_util

    sed -i "s|\[git, 'clone',|\[git, 'clone', '--filter=tree:0',|" ./utils/git-sync-deps
    log dependencies "$MINGW_PREFIX"/bin/python ./utils/git-sync-deps

    do_cmakeinstall -DSHADERC_SKIP_{TESTS,EXAMPLES,COPYRIGHT_CHECK}=ON \
        -DSHADERC_ENABLE_WERROR_COMPILE=OFF -DENABLE_GLSLANG_BINARIES=OFF \
        -DSPIRV_SKIP_EXECUTABLES=ON -DSPIRV_WERROR=OFF -DSKIP_{GLSLANG,SPIRV_TOOLS}_INSTALL=ON
    # Use the combined library to avoid linking lots of dependencies that only shaderc used separately.
    mv -f "$(file_installed shaderc_combined.pc)" "$(file_installed shaderc.pc)"
    do_checkIfExist
fi

_check=(libwhisper.a libggml{,-base,-cpu}.a whisper.{h,pc} ggml.h)
_whisper_vulkan=n
enabled vulkan && files_exist bin/glslc.exe libvulkan-1.a vulkan/vulkan.hpp SPIRV-Headers.pc &&
    _whisper_vulkan=y _check+=(libggml-vulkan.a)
if [[ $ffmpeg != no ]] && enabled whisper &&
    do_vcs "$SOURCE_REPO_WHISPER"; then
    do_uninstall "$LOCALDESTDIR"/include/ggml*.h include/{gguf,parakeet}.h \
        lib/cmake/{ggml,parakeet,whisper} lib{ggml-vulkan,parakeet}.a parakeet.pc "${_check[@]}"
    sed -i '/CMAKE_STATIC_LIBRARY_PREFIX ""/d' ggml/CMakeLists.txt
    case $CC in
    *clang)
        do_pacman_install omp
        _whisper_omp=-fopenmp=libomp _whisper_flags=
        ;;
    *) _whisper_omp="-fopenmp -lgomp" _whisper_flags=" -Wa,-muse-unaligned-vector-move" ;;
    esac
    _whisper_libs="-lwhisper -lggml -lggml-cpu -lggml-base"
    extracommands=(-DGGML_VULKAN=OFF)
    if [[ $_whisper_vulkan = y ]]; then
        _whisper_libs="-lwhisper -lggml -lggml-vulkan -lggml-cpu -lggml-base"
        extracommands=(-DGGML_VULKAN=ON -DVulkan_LIBRARY="$LOCALDESTDIR/lib/libvulkan-1.a")
    fi
    CFLAGS+="$_whisper_flags" CXXFLAGS+="$_whisper_flags" \
        do_cmakeinstall -DGGML_{NATIVE,CCACHE}=OFF -DWHISPER_BUILD_{TESTS,EXAMPLES,SERVER}=OFF \
        "${extracommands[@]}"
    sed -i -e "s|^Libs:.*|Libs: -L\${libdir} $_whisper_libs|" \
        -e "/^Libs:/a Libs.private: $_whisper_omp" "$LOCALDESTDIR/lib/pkgconfig/whisper.pc"
    [[ $_whisper_vulkan = y ]] &&
        sed -i '/^Libs:/i Requires.private: vulkan' "$LOCALDESTDIR/lib/pkgconfig/whisper.pc"
    do_checkIfExist
    unset _whisper_omp _whisper_flags _whisper_libs extracommands
fi
unset _whisper_vulkan

_check=(libplacebo.{a,pc})
_deps=(lib{vulkan-1,shaderc_combined}.a spirv-cross-c-shared.pc shaderc/shaderc.h)
if { [[ $mpv != n ]] ||
     { [[ $ffmpeg != no ]] && enabled libplacebo; } } &&
    do_vcs "$SOURCE_REPO_LIBPLACEBO"; then
    do_git_submodule
    do_pacman_install python-{mako,setuptools}
    do_uninstall "${_check[@]}"
    do_mesoninstall -Ddemos=false -Dd3d11=enabled
    do_checkIfExist
fi

if [[ $exitearly = EE6 ]]; then
    do_simple_print -p '\n\t'"${orange}Exit due to env var MABS_EXIT_EARLY set to EE6"
    exit 0
fi

enabled openssl && hide_libressl
if enabled libcdio || mpv_enabled cdda; then
    do_pacman_install libcdio-paranoia
    grep -ZlER -- "-R/mingw\S+" "$MINGW_PREFIX"/lib/pkgconfig/* | xargs -r -0 sed -ri 's;-R/mingw\S+;;g'
fi

if [[ $ffmpeg != no ]]; then
    do_pacman_remove python-rst2pdf
    do_pacman_install -m texinfo
    enabled libgsm && do_pacman_install gsm
    _check=(libsnappy.a snappy{,-c}.h)
    if enabled libsnappy && do_vcs "$SOURCE_REPO_SNAPPY"; then
        do_pacman_remove snappy
        do_uninstall include/snappy-{sinksource,stubs-public}.h lib/cmake/Snappy "${_check[@]}"
        do_cmakeinstall -DSNAPPY_BUILD_{TESTS,BENCHMARKS}=OFF
        do_checkIfExist
    fi
    if { enabled amf || ! disabled_any autodetect amf; } && do_pacman_install amf-headers; then
        do_uninstall include/AMF
    fi
    if enabled libssh; then
        do_pacman_install libssh
        grep_or_sed 'LIBSSH_STATIC' "$MINGW_PREFIX/lib/pkgconfig/libssh.pc" \
            $'/^Cflags:/a\\\nCflags.private: -DLIBSSH_STATIC\n/^Libs:/ i\\\nRequires.private: libssl libcrypto zlib\\\nLibs.private: -liphlpapi -lws2_32 -lpthread'
    fi
    _check=(libtheora{,enc,dec}.a theora{,enc,dec}.pc theora/theora.h)
    if enabled libtheora && do_vcs "$SOURCE_REPO_LIBTHEORA"; then
        do_pacman_remove libtheora
        do_uninstall include/theora libtheora{,enc,dec}.la "${_check[@]}"
        do_autogen
        do_separate_confmakeinstall --disable-{doc,spec,examples}
        do_checkIfExist
    fi
    enabled libcaca && do_pacman_install libcaca
    grep_or_sed 'CACA_STATIC' "$MINGW_PREFIX/lib/pkgconfig/caca.pc" \
        $'/^Cflags:/a\\\nCflags.private: -DCACA_STATIC\n/Requires:/s|[[:blank:]]*$| zlib|;s|[[:blank:]]+-lz||'
    _check=(libmodplug.{a,pc} libmodplug/modplug.h)
    if enabled libmodplug && do_vcs "$SOURCE_REPO_LIBMODPLUG"; then
        do_pacman_remove libmodplug
        do_uninstall include/libmodplug "${_check[@]}"
        do_cmakeinstall
        do_checkIfExist
    fi
    enabled libmodplug && do_addOption --extra-cflags=-DMODPLUG_STATIC
    _check=(libopenjp2.{a,pc})
    if enabled libopenjpeg && do_vcs "$SOURCE_REPO_OPENJPEG"; then
        do_pacman_remove openjpeg2
        do_uninstall "$LOCALDESTDIR"/include/openjpeg-* "$LOCALDESTDIR"/lib/cmake/openjpeg-* "${_check[@]}"
        do_cmakeinstall -DBUILD_CODEC=OFF
        do_checkIfExist
    fi
    if enabled libopenh264 && [[ $openh264 != source ]]; then
        do_uninstall q include/wels libopenh264.a openh264.pc
        # We use msys2's package for the header and import library so we don't build it, for licensing reasons
        do_pacman_install openh264
        if [[ -f $MINGW_PREFIX/lib/libopenh264.dll.a.dyn ]]; then
            # backup the static library
            mv -f "$MINGW_PREFIX"/lib/libopenh264.a{,.bak}
            # use the import library as a phony static library, as mpv doesn't look for .dll.a
            mv -f "$MINGW_PREFIX"/lib/libopenh264.{dll.a.dyn,a}
        fi
        [[ -f $MINGW_PREFIX/lib/libopenh264.dll.a ]] && mv -f "$MINGW_PREFIX"/lib/libopenh264.{dll.,}a
        _openh264_ver=$(pacman -Q "${MINGW_PACKAGE_PREFIX}-openh264" |
            awk '{sub(/^[^:]*:/, "", $2); sub(/-[^-]*$/, "", $2); print $2}')
        _openh264_dll=$(pacman -Qql "${MINGW_PACKAGE_PREFIX}-openh264" |
            awk -F/ '/\/bin\/libopenh264[^/]*\.dll$/ {print $NF}')
        [[ -n $_openh264_ver && -n $_openh264_dll ]] ||
            do_exit_prompt "Could not determine the installed OpenH264 version or DLL filename."
        if test_newer "$MINGW_PREFIX/bin/$_openh264_dll" "$LOCALDESTDIR/bin-video/$_openh264_dll" ||
            ! grep -Fq "$_openh264_ver" < <(get_dll_version "$LOCALDESTDIR/bin-video/$_openh264_dll"); then
            pushd "$LOCALDESTDIR/bin-video" >/dev/null || do_exit_prompt "Did you delete the bin-video folder?"
            do_wget -c -r -q \
                "https://ciscobinary.openh264.org/openh264-${_openh264_ver}-win64.dll.bz2" \
                libopenh264.dll.bz2 &&
                mv -f libopenh264.dll "$_openh264_dll"
            popd >/dev/null || do_exit_prompt "Did you delete the previous folder?"
        fi
        rm -f "$LOCALDESTDIR/bin-video/libopenh264.dll.bz2"
        unset _openh264_ver _openh264_dll
    fi
    _check=(libchromaprint.{a,pc} chromaprint.h)
    if enabled chromaprint && do_vcs "$SOURCE_REPO_CHROMAPRINT"; then
        do_pacman_remove chromaprint fftw
        do_uninstall "${_check[@]}"
        do_cmakeinstall -DFFT_LIB=kissfft -DKISSFFT_SOURCE_DIR="$PWD/src/3rdparty/kissfft" -DBUILD_{TOOLS,TESTS}=OFF
        grep_or_sed 'CHROMAPRINT_NODLL' "$LOCALDESTDIR/lib/pkgconfig/libchromaprint.pc" \
            '/^Cflags:/a Cflags.private: -DCHROMAPRINT_NODLL\nLibs.private: -lstdc++'
        do_checkIfExist
    fi
    enabled frei0r && do_addOption --extra-libs=-lpsapi
    enabled libklvanc && do_addOption --extra-libs=-lpthread
    enabled ladspa && do_pacman_install ladspa-sdk
    if enabled vapoursynth && pc_exists "vapoursynth"; then
        _ver=$($PKG_CONFIG --modversion vapoursynth)
        do_simple_print "${green}Compiling FFmpeg with Vapoursynth R${_ver}${reset}"
        do_simple_print "${orange}FFmpeg will need libvapoursynth.dll and vsscript.dll to run using vapoursynth demuxers"'!'"${reset}"
        unset _ver
    fi
    disabled autodetect && enabled iconv && do_addOption --extra-libs=-liconv
    if enabled_any cairo librsvg; then
        do_pacman_install cairo
        grep_or_sed ole32 "$MINGW_PREFIX"/lib/pkgconfig/cairo.pc \
            's/-lwindowscodecs/& -lole32/'
        grep_or_sed stdc++ "$MINGW_PREFIX"/lib/pkgconfig/cairo.pc \
            's/^Libs.private:.*/& -lstdc++/'
        do_addOption --extra-cflags=-DCAIRO_COMPILATION
    fi

    do_hide_all_sharedlibs

    _check=(libav{util,codec}.pc)
    disabled_any avfilter ffmpeg || _check+=(bin-video/ffmpeg.exe)
    if [[ $ffmpeg =~ shared ]]; then
        _check+=(libavutil.dll.a)
    else
        _check+=(libavutil.a)
        [[ $ffmpeg =~ both ]] && _check+=(bin-video/ffmpegSHARED)
    fi
    # todo: make this more easily customizable
    [[ $ffmpegUpdate = y ]] && enabled_any lib{aom,tesseract,vmaf,x265,vpx} &&
        _deps=(lib{aom,tesseract,vmaf,x265,vpx}.a)
    [[ $ffmpegUpdate = y ]] && enabled zlib &&
        _deps+=("$zlib_dir"/lib/libz.a)
    if do_vcs "$ffmpegPath" ffmpeg; then
        ff_base_commit=$(git rev-parse HEAD)
        do_changeFFmpegConfig "$license"
        # Keep option changes below in sync between FFMPEG_OPTS and FFMPEG_OPTS_SHARED.
        [[ -f ffmpeg_extra.sh ]] && source ffmpeg_extra.sh
        if enabled libsvthevc; then
            do_patch "https://raw.githubusercontent.com/1480c1/SVT-HEVC/master/ffmpeg_plugin/master-0001-lavc-svt_hevc-add-libsvt-hevc-encoder-wrapper.patch" am ||
                {
                    do_removeOption --enable-libsvthevc
                    do_removeOption FFMPEG_OPTS_SHARED "--enable-libsvthevc"
                }
        fi
        if enabled libsvtvp9; then
            do_patch "https://raw.githubusercontent.com/1480c1/SVT-VP9/master/ffmpeg_plugin/master-0001-Add-ability-for-ffmpeg-to-run-svt-vp9.patch" am ||
                {
                    do_removeOption --enable-libsvtvp9
                    do_removeOption FFMPEG_OPTS_SHARED "--enable-libsvtvp9"
                }
        fi
        if enabled libvvdec; then
            do_patch "https://raw.githubusercontent.com/wiki/fraunhoferhhi/vvdec/data/patch/v9-libvvdec.patch"  ||
                {
                    do_removeOption --enable-libvvdec
                    do_removeOption FFMPEG_OPTS_SHARED "--enable-libvvdec"
                }
        fi

        # Remove explicit include of DeckLinkAPI_v14_2_1.h since it's merged into the main file for Windows
        enabled decklink && sed -ri 's|#include <DeckLinkAPI_v14_2_1.h>||g' libavdevice/decklink_{dec,enc,common}.cpp

        # Bypass ffmpeg check for audiotoolbox
        enabled audiotoolbox && do_addOption --extra-libs=-lAudioToolboxWrapper && do_addOption --disable-outdev=audiotoolbox &&
            do_addOption FFMPEG_OPTS_SHARED --extra-libs=-lAudioToolboxWrapper && do_addOption FFMPEG_OPTS_SHARED --disable-outdev=audiotoolbox &&
            sed -ri "s/enabled audiotoolbox && check_apple_framework.*/enable audiotoolbox/g" configure

        if enabled gmp; then
            do_pacman_install gmp
            grep_and_sed '__declspec\(__dllimport__\)' "$MINGW_PREFIX"/include/gmp.h \
                's|__declspec\(__dllimport__\)||g' "$MINGW_PREFIX"/include/gmp.h
        fi

        _patches=$(git rev-list $ff_base_commit.. --count)
        if [[ $_patches -gt 0 ]]; then
            do_addOption "--extra-version=g$(git rev-parse --short $ff_base_commit)+$_patches"
            do_addOption FFMPEG_OPTS_SHARED "--extra-version=g$(git rev-parse --short $ff_base_commit)+$_patches"
        fi

        _uninstall=(include/libav{codec,device,filter,format,util,resample}
            include/lib{sw{scale,resample},postproc}
            libav{codec,device,filter,format,util,resample}.{dll.a,a,pc}
            lib{sw{scale,resample},postproc}.{dll.a,a,pc}
            "$LOCALDESTDIR"/lib/av{codec,device,filter,format,util}-*.def
            "$LOCALDESTDIR"/lib/{sw{scale,resample},postproc}-*.def
            "$LOCALDESTDIR"/bin-video/av{codec,device,filter,format,util}-*.dll
            "$LOCALDESTDIR"/bin-video/{sw{scale,resample},postproc}-*.dll
            "$LOCALDESTDIR"/bin-video/av{codec,device,filter,format,util}.lib
            "$LOCALDESTDIR"/bin-video/{sw{scale,resample},postproc}.lib
            )
        _check=()
        sedflags="prefix|bindir|shlibdir|cc|cxx|ld||pkg-config(-flags)?|extra-version"

        # --build-suffix handling
        opt_exists FFMPEG_OPTS "^--build-suffix=[a-zA-Z0-9-]+$" &&
            build_suffix=$(printf '%s\n' "${FFMPEG_OPTS[@]}" |
                sed -rn '/build-suffix=/{s;.+=(.+);\1;p}') ||
                build_suffix=""

        if [[ $ffmpeg =~ both ]]; then
            _check+=(bin-video/ffmpegSHARED/lib/"libavutil${build_suffix}.dll.a")
            FFMPEG_OPTS_SHARED+=("--prefix=$LOCALDESTDIR/bin-video/ffmpegSHARED")
        elif [[ $ffmpeg =~ shared ]]; then
            _check+=("libavutil${build_suffix}".{dll.a,pc})
            FFMPEG_OPTS_SHARED+=("--prefix=$LOCALDESTDIR"
                "--bindir=$LOCALDESTDIR/bin-video"
                "--shlibdir=$LOCALDESTDIR/bin-video")
        fi
        ! disabled_any debug "debug=gdb" &&
            ffmpeg_cflags=$(sed -r 's/ (-O[1-3]|-mtune=\S+)//g' <<< "$CFLAGS")

        # shared
        if [[ $ffmpeg != static ]] && [[ ! -f build_successful${bits}_shared ]]; then
            do_print_progress "Compiling ${bold}shared${reset} FFmpeg"
            do_uninstall bin-video/ffmpegSHARED "${_uninstall[@]}"
            [[ -f config.mak ]] && log "distclean" make distclean
            create_build_dir shared
            config_path=.. CFLAGS="${ffmpeg_cflags:-$CFLAGS}" \
            LDFLAGS+=" -L$LOCALDESTDIR/lib -L$MINGW_PREFIX/lib" \
                do_configure \
                --disable-static --enable-shared "${FFMPEG_OPTS_SHARED[@]}"
            # cosmetics
            sed -ri "s/ ?--($sedflags)=(\S+[^\" ]|'[^']+')//g" config.h
            do_make && do_makeinstall
            cd_safe ..
            files_exist "${_check[@]}" && touch "build_successful${bits}_shared"
        fi

        # static
        if [[ ! $ffmpeg =~ shared ]] && _check=(libavutil.{a,pc}); then
            do_print_progress "Compiling ${bold}static${reset} FFmpeg"
            [[ -f config.mak ]] && log "distclean" make distclean
            if ! disabled_any programs avcodec avformat; then
                if ! disabled swresample; then
                    disabled_any avfilter ffmpeg || _check+=(bin-video/ffmpeg.exe)
                    if { disabled autodetect && enabled_any sdl2 ffplay; } ||
                        { ! disabled autodetect && ! disabled_any sdl2 ffplay; }; then
                        _check+=(bin-video/ffplay.exe)
                    fi
                fi
                disabled ffprobe || _check+=(bin-video/ffprobe.exe)
            fi
            do_uninstall bin-video/ff{mpeg,play,probe}.exe{,.debug} "${_uninstall[@]}"
            create_build_dir static
            config_path=.. CFLAGS="${ffmpeg_cflags:-$CFLAGS}" \
            cc=$CC cxx=$CXX LDFLAGS+=" -L$LOCALDESTDIR/lib -L$MINGW_PREFIX/lib" \
                do_configure \
                --bindir="$LOCALDESTDIR/bin-video" "${FFMPEG_OPTS[@]}"
            # cosmetics
            sed -ri "s/ ?--($sedflags)=(\S+[^\" ]|'[^']+')//g" config.h
            do_make && do_makeinstall
            ! disabled_any debug "debug=gdb" &&
                create_debug_link "$LOCALDESTDIR"/bin-video/ff{mpeg,probe,play}.exe
            cd_safe ..
        fi
        do_checkIfExist
        [[ -f $LOCALDESTDIR/bin-video/ffmpeg.exe ]] &&
            create_winpty_exe ffmpeg "$LOCALDESTDIR"/bin-video/
        unset ffmpeg_cflags build_suffix
    fi
    # Fix linking to audiotoolboxwrapper
    enabled audiotoolbox && grep_or_sed "AudioToolboxWrapper" "$LOCALDESTDIR"/lib/pkgconfig/libavcodec.pc \
        's/(Libs: .*)/\1 -lAudioToolboxWrapper -lshlwapi -lshell32/'
fi

_check=(libde265.a)
[[ $standalone = y ]] && _check+=(bin-video/dec265.exe)
if [[ $libheif != n ]] &&
    do_vcs "$SOURCE_REPO_LIBDE265"; then
    do_uninstall "${_check[@]}"
    extracommands=()
    [[ $standalone = n ]] && extracommands+=(-DENABLE_{DE,EN}CODER=OFF)
    do_cmakeinstall video "${extracommands[@]}"
    do_checkIfExist
fi

_check=(bin-video/heif-{dec,enc,info,thumbnailer}.exe)
[[ $libheif = shared ]] && _check+=(bin-video/libheif.dll)
if [[ $libheif != n ]] &&
    do_vcs "$SOURCE_REPO_LIBHEIF"; then
    do_uninstall bin-video/heif-view.exe "${_check[@]}"
    do_pacman_remove python-rst2pdf
    do_patch https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/libheif/0001-Edit-CMakeLists.patch
    grep_and_sed 'SvtAv1PredStructure' libheif/plugins/encoder_svt.cc 's/SvtAv1PredStructure/PredStructure/g;s/SVT_AV1_PRED_//g'

    extracflags=()
    extracommands=(-DWITH_HEADER_COMPRESSION=ON -DWITH_UNCOMPRESSED_CODEC=ON -DBUILD_DOCUMENTATION=OFF \
        -DWITH_JPEG_{DE,EN}CODER=ON -DWITH_JPEG_{DE,EN}CODER_PLUGIN=OFF)

    pc_exists "libde265" &&
        extracommands+=(-DWITH_LIBDE265=ON -DWITH_LIBDE265_PLUGIN=OFF) &&
        extracflags+=(-DLIBDE265_STATIC_BUILD=1)
    pc_exists "kvazaar" &&
        extracommands+=(-DWITH_KVAZAAR=ON -DWITH_KVAZAAR_PLUGIN=OFF) &&
        extracflags+=(-DKVZ_STATIC_LIB=1)
    pc_exists "uvg266" &&
        extracommands+=(-DWITH_UVG266=ON -DWITH_UVG266_PLUGIN=OFF) &&
        extracflags+=(-DUVG_STATIC_LIB=1)

    pc_exists "x265" &&
        extracommands+=(-DWITH_X265=ON -DWITH_X265_PLUGIN=OFF)
    pc_exists "aom" &&
        extracommands+=(-DWITH_AOM_{DE,EN}CODER=ON -DWITH_AOM_{DE,EN}CODER_PLUGIN=OFF)
    pc_exists "dav1d" &&
        extracommands+=(-DWITH_DAV1D=ON -DWITH_DAV1D_PLUGIN=OFF)
    pc_exists "SvtAv1Enc" &&
        extracommands+=(-DWITH_SvtEnc=ON -DWITH_SvtEnc_PLUGIN=OFF)
    pc_exists "libvvenc" &&
        extracommands+=(-DWITH_VVENC=ON -DWITH_VVENC_PLUGIN=OFF)
    pc_exists "libvvdec" &&
        extracommands+=(-DWITH_VVDEC=ON -DWITH_VVDEC_PLUGIN=OFF)
    { pc_exists "openh264" || pacman -Q $MINGW_PACKAGE_PREFIX-openh264 > /dev/null 2>&1; } &&
        extracommands+=(-DWITH_OpenH264_DECODER=ON -DWITH_OpenH264_DECODER_PLUGIN=OFF)

    # linking difficulties
    pc_exists "rav1e" &&
        extracommands+=(-DWITH_RAV1E=OFF -DWITH_RAV1E_PLUGIN=OFF)
    pc_exists "libavcodec" "libavutil" &&
        extracommands+=(-DWITH_FFMPEG_DECODER=OFF -DWITH_FFMPEG_DECODER_PLUGIN=OFF)

    # this depends on CMake overrides -DBUILD_SHARED_LIBS=off in do_cmake, may break if that behavior changes.
    [[ $libheif = shared ]] && extracommands+=(-DBUILD_SHARED_LIBS=ON)
    CFLAGS+=" ${extracflags[*]}" CXXFLAGS+=" ${extracflags[*]}" \
        do_cmakeinstall video -DBUILD_TESTING=OFF -DWITH_GDK_PIXBUF=OFF "${extracommands[@]}"

    # this subfolder is for plugins and is empty since we didn't build any plugin so we delete it
    rmdir "$LOCALDESTDIR/lib/libheif" > /dev/null 2>&1
    do_checkIfExist
fi

if [[ $mpv != n ]] && pc_exists libavcodec libavformat libswscale libavfilter; then
    if [[ ${MPV_OPTS[lua]} == 5.1 ]]; then
        do_pacman_install lua51
    elif ! mpv_disabled lua &&
        _check=(bin-global/luajit.exe libluajit-5.1.a luajit.pc luajit-2.1/lua.h) &&
        do_vcs "$SOURCE_REPO_LUAJIT" luajit; then
        do_pacman_remove luajit lua51
        do_uninstall include/luajit-2.1 lib/lua "${_check[@]}"
        [[ -f src/luajit.exe ]] && log "clean" make clean
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/LuaJIT/0001-Add-win32-UTF-8-filesystem-functions.patch" am
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/LuaJIT/0002-win32-UTF-8-Remove-va-arg-and-.-and-unused-functions.patch" am
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/LuaJIT/0003-make-don-t-override-user-provided-CC.patch" am
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/LuaJIT/0004-pkgconfig-fix-pkg-config-file-for-mingw64.patch" am
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/LuaJIT/0005-Undo-rolling-release-stuff-since-it-s-not-useful-to-.patch" am
        sed -i "s|export PREFIX= /usr/local|export PREFIX=${LOCALDESTDIR}|g" Makefile
        sed -i "s|^prefix=.*|prefix=$LOCALDESTDIR|" etc/luajit.pc
        _luajit_args=("PREFIX=$LOCALDESTDIR" "INSTALL_BIN=$LOCALDESTDIR/bin-global" "INSTALL_TNAME=luajit.exe")
        do_make amalg HOST_CC="$CC" BUILDMODE=static \
            CFLAGS='-D_WIN32_WINNT=0x0602 -DUNICODE' \
            XCFLAGS="-DLUAJIT_ENABLE_LUA52COMPAT -DLUAJIT_ENABLE_GC64" \
            "${_luajit_args[@]}"
        do_makeinstall "${_luajit_args[@]}"
        do_checkIfExist
        unset _luajit_args
    fi

    _check=(libuchardet.a uchardet.pc uchardet/uchardet.h)
    if ! mpv_disabled uchardet && do_vcs "$SOURCE_REPO_UCHARDET"; then
        do_pacman_remove uchardet
        do_uninstall include/uchardet lib/cmake/uchardet "${_check[@]}"
        do_cmakeinstall -DBUILD_BINARY=OFF
        do_checkIfExist
    fi
    ! mpv_disabled libarchive && do_pacman_install libarchive

    _check=(EGL/egl.h)
    if mpv_enabled egl-angle && do_vcs "$SOURCE_REPO_ANGLE"; then
        do_simple_print "${orange}mpv will need libGLESv2.dll and libEGL.dll to use gpu-context=angle"'!'
        do_simple_print "You can find these in your browser's installation directory, usually."
        do_uninstall include/{EGL,GLES{2,3},KHR,platform} angle_gl.h \
            lib{GLESv2,EGL}.a "${_check[@]}"
        cp -Rf include/{EGL,KHR} "$LOCALDESTDIR/include/"
        do_checkIfExist
    elif ! mpv_disabled egl-angle && ! files_exist "${_check[@]}"; then
        mpv_disable egl-angle
    fi

    if ! mpv_disabled vapoursynth && pc_exists "vapoursynth"; then
        _ver=$($PKG_CONFIG --modversion vapoursynth)
        do_simple_print "${green}Compiling mpv with Vapoursynth R${_ver}${reset}"
        do_simple_print "${orange}mpv will need libvapoursynth.dll and vsscript.dll to use vapoursynth filter"'!'"${reset}"
        unset _ver
    fi

    _check=(libmujs.a mujs.pc mujs.h)
    if ! mpv_disabled javascript &&
        do_vcs "$SOURCE_REPO_MUJS"; then
        do_patch "https://github.com/ccxvii/mujs/compare/master...1480c1:mujs:pkgconfig/prefix.patch" am
        do_uninstall bin-global/mujs.exe "${_check[@]}"
        log clean env -i PATH="$PATH" "$(command -v make)" clean
        mujs_targets=(build/release/{mujs.pc,libmujs.a})
        if [[ $standalone != n ]]; then
            do_pacman_install readline
            mujs_targets+=(build/release/mujs)
            _check+=(bin-global/mujs.exe)
            sed -i "s;-lreadline;$($PKG_CONFIG --libs readline);g" Makefile
        fi
        extra_script pre make
        TEMP="${TEMP:-/tmp}" CPATH="${CPATH:-}" log "make" "$(command -v make)" \
            "${mujs_targets[@]}" prefix="$LOCALDESTDIR" bindir="$LOCALDESTDIR/bin-global"
        extra_script post make
        extra_script pre install
        [[ $standalone != n ]] && do_install build/release/mujs "$LOCALDESTDIR/bin-global"
        do_install build/release/mujs.pc lib/pkgconfig/
        do_install build/release/libmujs.a lib/
        do_install mujs.h include/
        extra_script post install
        grep_or_sed "Requires.private:" "$LOCALDESTDIR/lib/pkgconfig/mujs.pc" \
            's;Version:.*;&\nRequires.private: readline;'
        unset mujs_targets
        do_checkIfExist
    fi

    case $libmpv in
    shared)
        _check=(libmpv.dll.a bin-video/libmpv-2.dll mpv.pc)
        do_uninstall q libmpv.a
        ;;
    both) _check=(libmpv.{a,dll.a} bin-video/libmpv-2.dll mpv.pc) ;;
    *)
        _check=(libmpv.a mpv.pc)
        do_uninstall q bin-video/libmpv-2.dll libmpv.dll.a
        ;;
    esac
    ! mpv_disabled cplayer && _check+=(bin-video/mpv.{exe,com})
    _deps=(lib{ass,avcodec,shaderc_combined,placebo}.a spirv-cross-c-shared.pc "$MINGW_PREFIX"/lib/libuchardet.a)
    if do_vcs "$SOURCE_REPO_MPV"; then
        do_patch "https://github.com/mpv-player/mpv/compare/master...1480c1:mpv:initguid.patch" am
        do_uninstall share/man/man1/mpv.1 include/mpv share/doc/mpv etc/mpv "${_check[@]}"
        hide_conflicting_libs
        create_ab_pkgconfig
        mpv_cflags=() mpv_ldflags=()
        if ! mpv_disabled manpage-build || mpv_enabled html-build; then
            do_pacman_install python-docutils
        fi
        mpv_enabled pdf-build && do_pacman_install python-rst2pdf

        [[ -f mpv_extra.sh ]] && source mpv_extra.sh

        mapfile -t MPV_ARGS < <(mpv_build_args)
        [[ $libmpv =~ ^(shared|both)$ ]] && MPV_ARGS+=("--default-library=$libmpv")
        CFLAGS+=" ${mpv_cflags[*]}" LDFLAGS+=" ${mpv_ldflags[*]}" \
            do_mesoninstall video "${MPV_ARGS[@]}"
        unset MPV_ARGS mpv_cflags mpv_ldflags
        hide_conflicting_libs -R
        files_exist share/man/man1/mpv.1 && dos2unix -q "$LOCALDESTDIR"/share/man/man1/mpv.1
        create_winpty_exe mpv "$LOCALDESTDIR"/bin-video/ "export _started_from_console=yes"
        do_checkIfExist
    fi

    # python-rst2pdf adds libtiff, libwebp, lcms2, and many other libraries when installed
    # Uninstall as to not accidentally link the bundled package libraries when re-running the suite
    do_pacman_remove python-rst2pdf
fi

if [[ $bmx = y ]]; then
    _check=(liburiparser.a liburiparser.pc uriparser/Uri.h)
    [[ $standalone = y ]] && _check+=(bin-global/uriparse.exe)
    do_pacman_remove uriparser
    if do_vcs "$SOURCE_REPO_URIPARSER"; then
        do_uninstall include/uriparser "${_check[@]}"
        extracommands=()
        [[ $standalone = y ]] || extracommands+=(-DURIPARSER_BUILD_TOOLS=OFF)
        do_cmakeinstall global -DURIPARSER_BUILD_{DOCS,TESTS}=OFF "${extracommands[@]}"
        do_checkIfExist
        unset extracommands
    fi

    # libMXF and libMXF++ were moved into bmx.
    _check=(bin-video/{bmxtranswrap,{h264,mov,vc2}dump,mxf2raw,raw2bmx}.exe)
    _deps=(liburiparser.a)
    if do_vcs "$SOURCE_REPO_LIBBMX"; then
        (
            pushd deps/libMXF >/dev/null
            do_patch "https://github.com/bbc/libMXF/commit/0a9d2129f2a883d600369b031e1ee29dc808a193.patch" am
            popd >/dev/null
        ) || do_exit_prompt "Did you delete the libMXF folder?"
        do_uninstall libbmx-0.1.{{,l}a,pc} bin-video/bmxparse.exe \
            include/bmx-0.1 "${_check[@]}"
        do_cmakeinstall video -DUNIX=OFF -DBMX_BUILD_TESTING=OFF -DBMX_BUILD_WITH_LIBCURL=OFF -DLIBMXF_BUILD_TOOLS=OFF -DLIBMXF_BUILD_MXFDUMP=OFF
        do_checkIfExist
    fi
fi
enabled openssl && hide_libressl -R

if [[ $cyanrip = y ]]; then
    do_pacman_install libcdio-paranoia
    sed -ri 's;-R[^ ]*;;g' "$MINGW_PREFIX/lib/pkgconfig/libcdio.pc"

    _check=(libjansson.a jansson{.pc,.h,_config.h})
    if do_vcs "$SOURCE_REPO_JANSSON"; then
        do_pacman_remove jansson
        do_uninstall lib/cmake/jansson "${_check[@]}"
        do_cmakeinstall -DJANSSON_{EXAMPLES,BUILD_DOCS}=OFF -DJANSSON_WITHOUT_TESTS=ON
        do_checkIfExist
    fi

    _check=(libneon.a neon.pc neon/ne_utils.h)
    if do_vcs "$SOURCE_REPO_NEON"; then
        do_patch "https://github.com/notroj/neon/pull/69.patch" am
        do_uninstall include/neon "${_check[@]}"
        do_autogen
        do_separate_confmakeinstall --disable-{nls,debug,webdav}
        do_checkIfExist
    fi

    _deps=(libneon.a libxml2.a)
    _check=(libmusicbrainz5{,cc}.{a,pc} musicbrainz5/mb5_c.h)
    if do_vcs "$SOURCE_REPO_LIBMUSICBRAINZ"; then
        do_patch "https://github.com/metabrainz/libmusicbrainz/compare/master...wiiaboo:libmusicbrainz:master.patch" am
        do_uninstall "${_check[@]}" include/musicbrainz5
        CXXFLAGS+=" $($PKG_CONFIG --cflags libxml-2.0)" \
            LDFLAGS+=" $($PKG_CONFIG --libs libxml-2.0)" \
            do_cmakeinstall
        do_checkIfExist
    fi

    _deps=(libmusicbrainz5.a libcurl.a)
    _check=(bin-audio/cyanrip.exe)
    if do_vcs "$SOURCE_REPO_CYANRIP"; then
        do_patch "https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/cyanrip/0001-os_compat-re-add-cast-for-gcc-15-compat.patch" am
        old_PKG_CONFIG_PATH=$PKG_CONFIG_PATH
        _check=("$LOCALDESTDIR"/opt/cyanffmpeg/lib/pkgconfig/libav{codec,format}.pc)
        if flavor=cyan do_vcs "$ffmpegPath" ffmpeg; then
            do_uninstall "$LOCALDESTDIR"/opt/cyanffmpeg
            [[ -f config.mak ]] && log "distclean" make distclean
            mapfile -t cyan_ffmpeg_opts < <(
                enabled libmp3lame &&
                    printf '%s\n' "--enable-libmp3lame" "--enable-encoder=libmp3lame"
                if enabled libvorbis; then
                    printf '%s\n' "--enable-libvorbis" "--enable-encoder=libvorbis"
                else
                    echo "--enable-encoder=vorbis"
                fi
                if enabled libopus; then
                    printf '%s\n' "--enable-libopus" "--enable-encoder=libopus"
                else
                    echo "--enable-encoder=opus"
                fi
            )
            create_build_dir cyan
            config_path=.. do_configure "${FFMPEG_BASE_OPTS[@]}" \
                --prefix="$LOCALDESTDIR/opt/cyanffmpeg" \
                --disable-{programs,devices,filters,decoders,hwaccels,encoders,muxers} \
                --disable-{debug,protocols,demuxers,parsers,doc,swscale,network} \
                --disable-{avdevice,autodetect} \
                --disable-bsfs --enable-protocol=file,data \
                --enable-encoder=flac,tta,aac,wavpack,alac,pcm_s16le,pcm_s32le \
                --enable-muxer=flac,tta,ipod,wv,mp3,opus,ogg,wav,pcm_s16le,pcm_s32le,image2,singlejpeg \
                --enable-parser=png,mjpeg --enable-decoder=mjpeg,png \
                --enable-demuxer=image2,singlejpeg \
                --enable-{bzlib,zlib,lzma,iconv} \
                --enable-filter=hdcd \
                "${cyan_ffmpeg_opts[@]}"
            do_makeinstall
            files_exist "${_check[@]}" && touch ../"build_successful${bits}_cyan"
        fi
        unset cyan_ffmpeg_opts
        PKG_CONFIG_PATH=$LOCALDESTDIR/opt/cyanffmpeg/lib/pkgconfig:$LOCALDESTDIR/opt/cyanffmpeg/share/pkgconfig:$PKG_CONFIG_PATH

        cd_safe "$LOCALBUILDDIR"/cyanrip-git
        _check=(bin-audio/cyanrip.exe)
        _extra_cflags=("$(cygpath -m "$LOCALDESTDIR/opt/cyanffmpeg/include")"
            "$(cygpath -m "$LOCALDESTDIR/include")")
        _extra_ldflags=("$(cygpath -m "$LOCALDESTDIR/opt/cyanffmpeg/lib")"
            "$(cygpath -m "$LOCALDESTDIR/lib")")
        hide_conflicting_libs "$LOCALDESTDIR/opt/cyanffmpeg"
        CFLAGS+=" $(printf ' -I%s' "${_extra_cflags[@]}")" \
        LDFLAGS+="$(printf ' -L%s' "${_extra_ldflags[@]}")" \
            do_mesoninstall audio
        hide_conflicting_libs -R "$LOCALDESTDIR/opt/cyanffmpeg"
        do_checkIfExist
        PKG_CONFIG_PATH=$old_PKG_CONFIG_PATH
        unset old_PKG_CONFIG_PATH _extra_ldflags _extra_cflags
    fi
fi

if [[ $vlc = y ]] && pc_exists libavcodec libavformat libswscale; then
    do_pacman_remove libebml libmatroska libspatialaudio
    do_pacman_install qt6-static lua sqlite taglib libdvbpsi \
        libtiff libwebp libjpeg-turbo glib2 graphite2
    do_pacman_install -m bison flex

    _check=(bin/fxc.exe bin/d3dcompiler_47.dll)
    if do_vcs "$SOURCE_REPO_FXC2"; then
        do_uninstall "${_check[@]}"
        _mabs_fxc2=https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/fxc2
        do_patch "$_mabs_fxc2/0001-make-Vn-argument-as-optional-and-provide-default-var.patch" am
        do_patch "$_mabs_fxc2/0002-accept-windows-style-flags-and-splitted-argument-val.patch" am
        do_patch "$_mabs_fxc2/0003-Revert-Fix-narrowing-conversion-from-int-to-BYTE.patch" am
        do_patch "$_mabs_fxc2/0004-add-Fo-option-to-write-the-compiled-shader-to-a-bina.patch" am
        log build $CXX $CXXFLAGS -static -o fxc.exe fxc2.cpp -ld3dcompiler $LDFLAGS
        do_install fxc.exe dll/d3dcompiler_47.dll bin/
        do_checkIfExist
    fi

    _check=(libebml.a ebml/ebml_export.h libebml.pc)
    if do_vcs "$SOURCE_REPO_LIBEBML"; then
        do_uninstall include/ebml lib/cmake/EBML "${_check[@]}"
        do_cmakeinstall
        do_checkIfExist
    fi

    _check=(libmatroska.a matroska/KaxTypes.h libmatroska.pc)
    _deps=(libebml.a)
    if do_vcs "$SOURCE_REPO_LIBMATROSKA"; then
        do_uninstall include/matroska lib/cmake/Matroska "${_check[@]}"
        do_cmakeinstall
        grep_or_sed MATROSKA_STATIC_DEFINE "$LOCALDESTDIR/lib/pkgconfig/libmatroska.pc" 's/^Cflags:.*/& -DMATROSKA_STATIC_DEFINE/'
        do_checkIfExist
    fi

    _check=(libspatialaudio.a spatialaudio.pc spatialaudio/Ambisonics.h)
    if do_vcs "$SOURCE_REPO_SPATIALAUDIO"; then
        do_uninstall include/spatialaudio "${_check[@]}"
        do_mesoninstall
        do_checkIfExist
    fi

    _check=(libmedialibrary.a medialibrary.pc medialibrary/IMediaLibrary.h)
    if do_vcs "$SOURCE_REPO_MEDIALIBRARY"; then
        do_uninstall include/medialibrary "${_check[@]}"
        do_mesoninstall -D{libvlc,tests}=disabled
        do_checkIfExist
    fi

    _check=(vlc/{vlc,vlc-cache-gen}.exe vlc/lib{vlc,vlccore}.dll vlc/plugins/plugins.dat)
    _deps=(libavcodec.pc libmatroska.a libspatialaudio.a medialibrary.pc bin/fxc.exe)
    if do_vcs "$SOURCE_REPO_VLC"; then
        do_uninstall vlc
        _mabs_vlc=https://raw.githubusercontent.com/m-ab-s/mabs-patches/master/vlc
        do_patch "$_mabs_vlc/0001-qt-meson-fix-the-QT_INSTALL_BINS-lookup.patch" am
        do_patch "$_mabs_vlc/0002-qt-meson-add-the-qtconf-option.patch" am
        do_patch "$_mabs_vlc/0003-qt-get-QRhiImplementation-without-a-patched-Qt.patch" am
        _qt=$(cygpath -m "$MINGW_PREFIX/qt6-static") _qtconf=$(cygpath -m "$PWD")/qt.conf
        printf '%s\n' '[Paths]' "Prefix=$_qt" Headers=include/qt6 {Arch,Host,}Data=share/qt6 \
            {Host,}LibraryExecutables=share/qt6/bin Plugins=share/qt6/plugins \
            QmlImports=share/qt6/qml Translations=share/qt6/translations > qt.conf
        printf '%s\n' '[binaries]' "qmake6 = ['$_qt/bin/qmake6.exe', '-qtconf', '$_qtconf']" > qt6.ini
        do_wget -c -r -q "https://raw.githubusercontent.com/qt/qtbase/v$("$_qt/bin/qmake6.exe" -query QT_VERSION)/src/3rdparty/D3D12MemoryAllocator/D3D12MemAlloc.h" \
            modules/gui/qt/D3D12MemAlloc.h
        _cxxlib=-l:libstdc++.a
        [[ $CC = *clang ]] && _cxxlib=-l:libc++.a
        C_INCLUDE_PATH=$(cygpath -m "$LOCALDESTDIR/include") \
        CFLAGS+=" -DGNUTLS_INTERNAL_BUILD" \
        LDFLAGS+=" -L$(cygpath -m "$LOCALDESTDIR/lib") -liconv $_cxxlib" \
            do_mesoninstall --prefix="$LOCALDESTDIR/vlc" --default-library=shared --native-file="$(cygpath -m "$PWD")/qt6.ini" \
            -D{tests,ncurses,nsis,wix}=disabled -Dqt=enabled -Dqtconf="$_qtconf" -Dmerge-ffmpeg=true
        find "$LOCALDESTDIR/vlc/plugins" -name '*.dll.a' -delete
        log cachegen "$LOCALDESTDIR/vlc/vlc-cache-gen.exe" "$LOCALDESTDIR/vlc/plugins"
        do_checkIfExist
        unset _qt _qtconf _cxxlib
    fi
fi

do_simple_print -p "${orange}Finished $bits compilation of all tools${reset}"

clean_suite
if [[ -f $LOCALBUILDDIR/post_suite.sh ]]; then
    do_simple_print -p "${green}Executing post_suite.sh${reset}"
    source "$LOCALBUILDDIR"/post_suite.sh || true
fi
do_simple_print -p "${green}Compilation successful.${reset}"
do_simple_print -p "${green}This window will close automatically in 5 seconds.${reset}"
sleep 5

# media-autobuild_suite

Before opening an issue, check if it's an issue directly from executing the suite. This isn't Doom9, reddit, stackoverflow or any other forum for general questions about the things being compiled. This script builds them, that's all.

This source code is also mirrored in [GitLab](https://gitlab.com/RiCON/media-autobuild_suite).

Most git sources in the suite use GitHub, so if it's down, it's probably useless to run the suite at that time.

## Download

**[Click here to download latest version](https://github.com/m-ab-s/media-autobuild_suite/archive/master.zip)**

For information about the compiler environment see the wiki, there you also have a example of how to compile your own tools.

## Included Tools And Libraries

“MSYS2 package” refers to a native Windows package for the selected build environment (UCRT64 or CLANG64), installed from the MSYS2 repositories via pacman.

### [Information about FFmpeg external libraries](https://github.com/m-ab-s/media-autobuild_suite/wiki/ffmpeg_options.txt)

- FFmpeg (shared or static) with these libraries and features (all optional, but enabled by default unless said otherwise; subject to license and platform restrictions):
    - Light build:
        - amf (AMD AMF headers, MSYS2 package)
        - bzlib (MSYS2 package)
        - cuda (built-in)
        - cuda-llvm (built-in)
        - cuvid (built-in)
        - d3d11va (built-in)
        - d3d12va (built-in)
        - dxva2 (built-in)
        - ffnvcodec (git)
        - iconv (MSYS2 package)
        - libaom (git)
        - libdav1d (git)
        - libfdk-aac (git)
            - needs non-free license if not LGPL
        - libsvtav1 (git)
        - libmp3lame (MSYS2 package)
        - libopus (git)
        - libvorbis (git)
        - libvpl (git)
        - libvpx (git)
        - libx264 (git)
        - libx265 (git)
        - lzma (MSYS2 package)
        - mediafoundation (built-in)
        - nvdec (built-in)
        - nvenc (built-in)
        - schannel with gmp (MSYS2 package)
            - enabled by default if openssl, libtls, mbedtls or gnutls aren't enabled
            - gmp can be switched by gcrypt (MSYS2 package) with --enable-gcrypt
        - sdl2 (sdl2-compat git, statically linked with SDL3 git) (needed for ffplay)
            - enabled by default, use --disable-sdl2 if unneeded
        - zlib (see the zlib variants under other tools)
    - Zeranoe-emulating build (in addition to Light)
        - avisynth (AviSynthPlus headers, git; needs avisynth dll installed)
        - fontconfig (latest release)
        - only one of these TLS libs (including schannel) can be enabled at once:
            - when multiple compatible backends are requested, the suite prefers OpenSSL, libtls, mbedTLS, GnuTLS, then SChannel
            - openssl (MSYS2 package)
                - OpenSSL 3.0+ (Apache-2.0) is supported with LGPL and GPLv3
            - libtls (from libressl) (latest release)
                - needs non-GPL license
            - mbedtls (MSYS2 package)
                - disabled by default
                - requires a version3 license mode (LGPLv3, GPLv3 or non-free)
            - gnutls (3.8.13)
        - libass (git)
            - by default with DirectWrite backend
            - if --enable-fontconfig, fontconfig backend included
            - with harfbuzz (git)
        - libbluray (git)
            - BD-J support requires installation of Java JDK
            - BD-J support after compilation probably only requires JRE (untested)
        - libfreetype (latest release)
        - libgsm (MSYS2 package)
        - libharfbuzz (git)
        - libmysofa (git)
            - needed for sofalizer filter
        - libopencore-amrnb / libopencore-amrwb (MSYS2 package)
        - libopenjpeg (openjpeg2, MSYS2 package)
        - libopenmpt (git, Latest OpenMPT branch)
        - librav1e (git)
        - libshine (git)
        - libsnappy (MSYS2 package)
        - libsoxr (git)
        - libspeex (git)
        - libsrt (git)
        - libtheora (MSYS2 package)
        - libtwolame (MSYS2 package)
        - libvidstab (git)
        - libvmaf (git)
        - libvo-amrwbenc (git)
        - libwebp (git)
        - libxml2 (git)
        - libxvid (MSYS2 package)
            - built from git instead if standalone binaries are enabled
        - libzimg (git)
    - Full build (in addition to Zeranoe)
        - audiotoolbox (AudioToolboxWrapper, git)
            - requires Apple runtime DLLs, extracted from the latest iTunes installer by the suite
        - cairo (MSYS2 package)
        - chromaprint (MSYS2 package)
        - cuda-nvcc (needs CUDA SDK installed)
            - needs non-free license
            - disabled by default
            - disabled if cuda-llvm is enabled
        - decklink (16.6)
            - needs non-free license
        - frei0r (git)
        - ladspa (MSYS2 package)
        - libaribb24 (git)
        - libaribcaption (git)
        - libastcenc (git)
        - libbs2b (3.1.0)
        - libcaca (MSYS2 package)
        - libcdio (MSYS2 package)
        - libcodec2 (git)
        - libcurl (git)
        - libdavs2 (git)
        - libdvdnav (git)
        - libdvdread (git)
        - libfdk-xhe-aac (git)
            - needs non-free license if not LGPL
        - libflite (git)
        - libfribidi (git)
        - libgme (git)
        - libilbc (git)
        - libjxl (git)
        - libklvanc (git)
            - used by decklink
        - libkvazaar (git)
        - lcms2 (git)
        - liblc3 (git)
        - liblcevc-dec (git)
        - liblensfun (git)
        - libmodplug (MSYS2 package)
        - libmpeghdec (git)
            - needs non-free license
        - liboapv (git)
        - libopencolorio (git)
        - libopencv (git, 4.x branch)
            - only the core and imgproc modules are built
        - libopenh264 (git)
            - only when compiling from source, which removes the royalty coverage in [Cisco's binary license](https://www.openh264.org/BINARY_LICENSE.txt)
        - libplacebo (git)
        - libqrencode (git)
        - libquirc (git)
        - librabbitmq (rabbitmq-c, git)
        - librist (git)
        - librsvg (git)
        - librtmp (git)
            - disabled by default
        - librubberband (git)
        - libssh (MSYS2 package)
        - libsvthevc (git) (using non-upstream patch)
        - libsvtjpegxs (git)
        - libsvtvp9 (git) (using non-upstream patch)
        - libtesseract (git)
        - libuavs3d (git)
        - libvvenc (git)
        - libvvdec (git) (using non-upstream patch)
        - libxavs (git)
        - libxavs2 (git)
        - libxevd (git)
        - libxeve (git)
        - libzmq (git)
        - libzvbi (git)
        - lv2 (lilv, git)
        - openal (git)
        - vaapi (libva, git)
            - needs the VA-on-D3D12 driver from Mesa to be used, see [Notes about VAAPI](#notes-about-vaapi)
        - vapoursynth (R82)
        - vulkan (git)
        - whisper (whisper.cpp, git)
            - requires a whisper.cpp model file at runtime
            - uses Vulkan for GPU acceleration if vulkan is enabled
    - Full shared dependencies (in addition to Full)
        - libonnxruntime (official NuGet package)
            - disabled by default
            - CPU-only build, without CUDA or DirectML
            - requires onnxruntime.dll, which is installed next to ffmpeg.exe
            - telemetry is turned off unless `ORT_DISABLE_TELEMETRY` is already set, set it to `0` to keep it on
        - libopenh264 (official binaries)
            - disabled by default
            - OpenH264 Video Codec provided by Cisco Systems, Inc.
        - libopenvino (official binaries)
            - disabled by default
            - requires the OpenVINO runtime DLLs (about 230 MB), which are installed next to ffmpeg.exe
        - libtensorflow (official binaries, 2.18.1)
            - disabled by default
            - CPU-only build, without CUDA
            - requires tensorflow.dll (about 950 MB), which is installed next to ffmpeg.exe
            - 2.18.1 is the last version with Windows binaries
        - opencl (headers and import definitions from Khronos git)
            - requires OpenCL.dll and an OpenCL implementation at runtime

- other tools
    - aom (git)
    - av1an (git)
        - requires an installed or portable copy of [64-bit Python 3.12.x](https://www.python.org/downloads/) and [Vapoursynth](https://github.com/vapoursynth/vapoursynth/releases/latest)
    - avs2 tools: xavs2 and davs2 (git)
        - davs2 can optionally be built from an unofficial fork with 10-bit support
    - bmx (git)
    - curl (git) with WinSSL/LibreSSL/OpenSSL/mbedTLS/GnuTLS backend
    - cyanrip (git)
    - dav1d (git)
    - dovi_tool (git)
    - dssim (git)
    - exhale (git)
    - faac (git)
    - fdk-aac (git)
    - flac (git)
    - gifski (git)
        - with optional built-in video support (ffmpeg 8.0)
    - haisrt tools (git)
    - hdr10plus_tool (git)
    - jo (git)
    - jpegli tools (git)
    - jpeg-xl tools (git)
    - jq (git)
    - kvazaar (git)
    - lame (4.1)
    - libaacs (git) (shared)
    - libavif (git) with following encoders/decoders:
        - aom (enc/dec)
        - dav1d (dec only)
        - rav1e (enc only)
        - svt-av1 (enc only)
    - libheif (git) with following encoders/decoders:
        - x265 (enc only)
        - kvazaar (enc only)
        - libde265 (dec only)
        - aom (enc/dec)
        - dav1d (dec only)
        - svt-av1 (enc only)
        - vvenc & vvdec
        - uvg266 (enc only)
        - libjpeg (enc/dec)
        - openh264 (dec only)
        - uncompressed
    - libbdplus (git) (shared)
    - mediainfo cli (git)
    - mp4box (git)
    - mpv (git) including in addition to ffmpeg libs:
        - Base build (ffmpegChoice=2 or 3)
            - ANGLE Headers (git)
                - requires ANGLE shared libraries from somewhere else (i.e. Chrome, Firefox) for gpu-context=angle support
            - dvdnav (git)
            - lcms2 (git)
            - libarchive (MSYS2 package)
            - libass (git)
            - libbluray (git)
                - BD-J support requires installation of Java JDK
                - BD-J support after compilation probably only requires JRE (untested)
            - libcdio-paranoia (MSYS2 package) for cdda
            - luajit (git)
            - mujs (git)
            - rubberband (git)
            - uchardet (MSYS2 package)
            - vulkan, shaderc, spirv-cross, libplacebo (git)
            - vapoursynth (R82)
            - libmpv: static, shared (libmpv-2.dll) or both, chosen when asked to build mpv
        - Full build (ffmpegChoice=4)
            - openal (git)
            - sdl2 (git) for sdl2-audio, sdl2-video and sdl2-gamepad
    - opus-tools (git)
    - rav1e (git)
    - ripgrep (git)
    - rtmpdump (git)
    - sox (git)
    - speex (git)
    - svt-av1 (git)
    - svt-hevc (git)
    - svt-vp9 (git)
    - tesseract (git)
    - uvg266 (git)
    - vlc (git)
        - libebml & libmatroska (git)
        - libspatialaudio (git)
        - medialibrary (git)
        - qt6-static (MSYS2 package)
    - vvenc & vvdec (git)
    - vorbis-tools (git)
    - vpx (VP8 and VP9 8, 10 and 12 bit) (git)
    - webp tools (git)
    - x264 (8 and 10 bit, with l-smash [mp4 output], lavf and ffms2) (git)
    - x265 (8, 10 and 12 bit) (git)
    - xvc (git) (unsupported)
    - xvid (git)
    - zlib (git or MSYS2 package)
        - minizip, miniunzip (git)
    - zlib (Chromium fork, git)
        - minizip, minigzip (git)
    - zlib-ng (git)
        - minizip, minigzip (minizip-ng, git)
    - zlib-rs (git) [Unstable, known issues]

--------

## Requirements

- Windows 64-bits (tested with Win10 & Win11 64-bits)
  - 32-bit Windows hosts are not supported. The suite no longer builds 32-bit targets.
- NTFS drive
- 18GB+ disk space for a 64-bit build
- 4GB+ RAM
- At least Powershell 4, Powershell core is not supported at this time
  - Powershell 5.1 can be downloaded [here](https://www.microsoft.com/en-us/download/details.aspx?id=54616)

## Information

This tool is inspired by the very nice, linux cross-compiling tool from Roger Pack (rdp):
<https://github.com/rdp/ffmpeg-windows-build-helpers>

It is based on msys2 and tested under Windows 10 and 11.
<https://www.msys2.org/>

I use some jscript parts from nu774:
<https://github.com/nu774/fdkaac_autobuild>

Thanks to all of them!

This Windows Batchscript setups a Mingw-w64/GCC compiler environment for building ffmpeg and other media tools under Windows.
After building the environment it retrieves and compiles all tools. All tools get static compiled, no external .dlls needed (with some optional exceptions)

The suite uses the MSYS2 UCRT64 environment by default. CLANG64 can be selected as an experimental alternative; it may be less stable than UCRT64.

How to use it:

- Download the file, and extract it to your target folder or `git clone` the project. Compilers and tools will get installed there. Please make sure you use a folder with a short path and without space characters. A good place might be: C:\mabs
- Double click the media-autobuild_suite.bat file
- The suite builds Windows 64-bit binaries only; 32-bit targets are no longer supported.
- UCRT64 is the default compiler environment. CLANG64 is available as experimental support.
- Select if you want to compile non-free tools like "fdk-aac"
- Select the numbers of CPU (cores) you want to use
- Wait a little bit, and hopefully after a while you'll find all your "*.exe" tools under local64\bin-(audio|global|video)

The script writes an .ini file at /build/media-autobuild_suite.ini, so you only need to make these choices the first time what you want to build.

The script doesn't build any registry key or system variables, when you don't need it any more you can delete the folder and your system will be clean. Building everything from scratch takes about ~3 hours depending on how many CPU cores are utilized and what is enabled.

Check [forcing-recompilations](./doc/forcing-recompilations.md) for documentation on how you can force a rebuild of all libs/binaries.

To save a bit of space after compiling, you can delete all source folders (except the folders with a "-git" or "-svn" on end) in /build. There's an option in the .bat for the script to remove these folders automatically. To save even more space, you can delete /msys64 after compiling. If the suite is run after /msys64 has been deleted, it will download again.

Have fun!

## Troubleshooting

If there's some error during compilation follow these steps:

1. Make sure you're using the latest version of this suite by downloading the [latest version](https://github.com/m-ab-s/media-autobuild_suite/archive/master.zip) and replacing all files with the new ones;
2. If you know which part it's crashing on, delete that project's folder in /build and run the script again (ex: if x264 is failing, try deleting x264-git folder in /build);
3. If it still doesn't work, [create an issue](https://github.com/m-ab-s/media-autobuild_suite/issues/new/choose) and attach the `logs.zip` that the script gives to the issue page.
4. If the problem isn't reproducible by the contributors of the suite, it's probably a problem on your side. Delete /msys64 and /local64 if they exist. /build is usually safe to keep and saves time;
5. If the problem is reproducible, it could be a problem with the package itself or the contributors will find a way to probably make it work.
6. If you compile with `--enable-cuda-nvcc`, see [Notes about CUDA SDK](#notes-about-cuda-sdk)

## What The Individual Files Do

`media-autobuild_suite.bat`

- This file sets up the msys2 system and the compiler environment. For normal use you only have to start this file. Every time you start this batch file it runs through the process, but after the first time it only checks some variables and run updates to the MinGW environment. After that it only compiles the tools that get updates from git.

`/build/media-autobuild_suite.ini`

- This file get generated after the first start and saves the settings that you have selected. Before the next run you can edit it.

`/build/media-suite_compile.sh`

- This is the compiling script, it builds all the libs and tools we want, like ffmpeg, etc. You can also inspect it and see how to compile your own tools. Normally you can copy the code and paste it in the mintty shell (except `make -j $cpuCount`, here you need to put your cpu count). You don't need to start this script, it's called by the batch script.

`/build/media-suite_update.sh`

- This script runs every time you run the batch file. It checks for updates from msys2's pacman etc.

`/build/media-suite_helper.sh`

- This script contains helper functions used by compile and update that can also be `source`'d by the user if desired.

`/build/media-suite_deps.sh`

- This script contains the URLs for each git repo used by `build/media-suite_compile.sh`. These URLs can be appended with `#branch=BRANCH`, `#commit=COMMITHASH`, or `#tag=TAG` to build from a branch, commit, or tag respectively. They can also be replaced to build from forked repositories (For example, changing `SOURCE_REPO_SVTAV1=https://gitlab.com/AOMediaCodec/SVT-AV1.git` to `SOURCE_REPO_SVTAV1=https://github.com/gianni-rosato/svt-av1-psy.git`).

`/build/media-suite_deps_extra.sh`

- This file is meant for overriding URLS in `media-suite_deps.sh` or adding new variables that can be used in the extra scripts. It is sourced by `media-suite_compile.sh` and `media-suite_update.sh` if it exists.
- This file is not meant to be checked in, and is meant to be created and edited by the user.

`/build/ffmpeg_options.txt` & `/build/mpv_options.txt`

- If you select the option to choose your own FFmpeg/mpv optional libraries, these files will contain options that get sent to FFmpeg/mpv's configure script before compiling. Edit them as you wish to get a custom FFmpeg/mpv with or without any features available, if supported by the suite.

## Optional User Files

`/local64/etc/custom_profile` & `$HOME/custom_build_options`

- Put here any general/platform tweaks that you need for _your_ specific environment. See `/local64/etc/profile2.local` for example usage.

## Custom Patches

Using custom patches is not officially supported, if you do use custom patches, do not expect much support from this suite. Either go to the patch's author or to a forum for help

- It is assumed that you, the reader, have enough knowledge of bash specifically in order to understand some basic terminology. If not, please look up what you do not know.
- It is highly recommended to look through the [compile script](build/media-suite_compile.sh) for the exact package you want to modify and cross-reference the functions with the [helper script](build/media-suite_compile.sh) to see what is actually being done.
- Although it is recommended to use the functions provided in the helper script, there is nothing stopping you from using the actual commands.

--------

- To use a custom patch, within the build folder, create a script with the filename: `<repository's name>_extra.sh`.
  - For ffmpeg, the folder name is ffmpeg-git, but the repository's name would be ffmpeg: `ffmpeg_extra.sh`.
  - For game-music-emu, the folder name is game-music-emu-0.6.2, but the repository's name would be game-music-emu: `game-music-emu_extra.sh`
  - Case-sensitivity applies, so for the folder name SVT-VP9-git (repo name SVT-VP9), the script filename would be: `SVT-VP9_extra.sh`

- The commands will run in the cloned/unzipped folder unless otherwise stated. (flac_extra.sh would run commands within flac-git)

To reference the cloned folder itself (`flac-git` `ffmpeg-git`) you can use the variable `${REPO_DIR}`.
To reference the generated build folder, use `${REPO_DIR}/build-${bits}` to reference the build-64bit folder.

- For some packages, the build folder may be slightly different (`build-shared-${bits}` for shared ffmpeg or `build-light-${bits}` for light build, etc. Try to compile at least once to see what folders are generated or look through the [compile script](build/media-suite_compile.sh))

Build scripts run for 64-bit Windows targets.\
Be careful with certain packages due to their unique build process (x265, x264, and some others) so make sure to check the compile script

Example Script: `/build/aom_extra.sh` for `aom-git`

``` bash
#!/bin/bash

# Don't automatically run cmake || configure
touch do_not_reconfigure

# Commands to run before running cmake
_pre_cmake(){
    # Installs libwebp
    do_pacman_install libwebp
    # Downloads the patch and then applies the patch
    do_patch "https://gist.githubusercontent.com/1480c1/9fa9292afedadcea2b3a3e067e96dca2/raw/50a3ed39543d3cf21160f9ad38df45d9843d8dc5/0001-Example-patch-for-learning-purpose.patch"
    # Change directory to the build folder
    cd_safe "build-${bits}"
    # Run cmake with custom options. This will override the previous cmake commands.
    # $LOCALDESTDIR refers to local64
    cmake .. -G"Ninja" -DCMAKE_INSTALL_PREFIX="$LOCALDESTDIR" \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_COMPILER=clang \
        -DBUILD_SHARED_LIBS=off -DENABLE_TOOLS=off
}

_post_cmake(){
# post cmake and post configure will be unavailable due to "touch do_not_reconfigure"
# as the do_not_reconfigure flag will skip the post commands.
}

# Commands to run before building using ninja
_pre_ninja(){
    # Change directory to the build folder (Absolute path or relative to aom-git)
    cd_safe "build-${bits}"
    # applies a local patch (Absolute or relative to aom-git)
    do_patch "My-Custom-Patches/test-diff-files.diff"
    # run a custom ninja command.
    ninja aom_version_check
    # Not necessary, but just for readability sake
    cd_safe ..
}

```

Example Script: `/build/ffmpeg_extra.sh` for `ffmpeg-git`

``` bash
#!/bin/bash

# Force to the suite to think the package has updates to recompile.
# Alternatively, you can use "touch recompile" for a similar effect.
touch custom_updated

_pre_configure(){
    #
    # Apply a patch from ffmpeg's patchwork site.
    do_patch "https://patchwork.ffmpeg.org/patch/12563/mbox/" am
    #
    # Apply a local patch inside the directory where is "ffmpeg_extra.sh"
    patch -p1 -i "$LOCALBUILDDIR/ffmpeg-0001-my_patch.patch"
    #
    # Add extra configure options to ffmpeg (ffmpeg specific)
    # If you want to add something to ffmpeg not within the suite already
    # you will need to install it yourself, either through pacman
    # or compiling from source.
    FFMPEG_OPTS+=(--enable-libsvthevc)
    #
}

_post_make(){
    # Don't run configure again.
    touch "$(get_first_subdir -f)/do_not_reconfigure"
    # Don't clean the build folder on each successive run.
    # This is for if you want to keep the current build folder as is and just recompile only.
    touch "$(get_first_subdir -f)/do_not_clean"
}
```

For a list of possible directive, look under `unset_extra_script` in [media-suite_helper.sh](build/media-suite_helper.sh).
Beware as they may change in the future.

## Notes about Vulkan-Loader

Libplacebo and mpv needs Vulkan-Loader.And Vulkan-Loader of this suite uses the statically linked [Vulkan-Shim-Loader](https://github.com/BtbN/Vulkan-Shim-Loader), which loads `vulkan-1.dll`(usually installed with the graphics driver) at runtime. Thus the suite does not support `--enable-vulkan-static` for FFmpeg.

## Notes about VAAPI

libva is linked statically, so FFmpeg runs without any extra files when `vaapi` is enabled. The VAAPI driver is only loaded when a VAAPI device is opened, for example with `-hwaccel vaapi` or `-init_hw_device vaapi`. On Windows the driver is `vaon12` from Mesa, which works on GPUs with D3D12 video support.

To use it:

1. Download Microsoft's [Video Acceleration Compatibility Pack](https://www.nuget.org/packages/Microsoft.Direct3D.VideoAccelerationCompatibilityPack). It's a NuGet package, which is a zip archive.
2. Copy `vaon12_drv_video.dll` and `dxil.dll` from `build/native/x64/bin` into a folder of your choice.
3. Set the `LIBVA_DRIVERS_PATH` environment variable to that folder.

`vaon12` is the default driver name on Windows, so `LIBVA_DRIVER_NAME` doesn't need to be set.

## Notes about CUDA SDK

### This is for cuda-nvcc, not for NVENC, it is built with ffmpeg by default

For `--enable-cuda-nvcc` to work, you need NVIDIA's [CUDA SDK](https://developer.nvidia.com/cuda-toolkit) installed with `CUDA_PATH` variable to be set system-wide (Usually set by default on CUDA SDK install) and VS2017 or better installed which should come with `vswhere.exe`.\
If for some reason `CUDA_PATH` isn't set and/or `vswhere.exe` isn't installed, you need to export the `CUDA_PATH` variable path using the above mentioned user files and manually export the correct `PATH` including the absolute `cygpath` converted path to MSVC's `cl.exe`.

`--enable-cuda-nvcc` is disabled if `--enable-cuda-llvm` is enabled.

### You do not need to do the following if you installed the SDK with the default locations etc and you have 8.3 short paths enabled or if you installed to a directory without any spaces

If you did not understand any of the words above, assume the best and hope the compilation will succeed the first time, else try reinstalling the SDK and MSVC to a path without any spaces.

You will only need to be worried if running the following command in the mintty terminal produces a path with a space or if you have 8.3 short paths disabled.

```bash
cygpath -sm "$CUDA_PATH"
```

If running the above command produces a path with a space, you will need to either disable cuda or reinstall your cuda sdk to a path without spaces.

### Nothing should be disabled manually when installing CUDA SDK as disabling random things can cause the compilation to fail

For example, if you need to manually set the `CUDA_PATH` and include in the `PATH` the binaries for MSVC `cl.exe` and `nvcc.exe`, add this bit of bash script inside a text file in `/local64/etc/custom_profile`:

```bash
# adapt these to your environment
_cuda_basepath="C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA"
_cuda_version=10.0

_msvc_basepath="C:\Program Files (x86)\Microsoft Visual Studio\2017\Community\VC\Tools\MSVC"
_msvc_version=14.15.26726
_msvc_hostarch=x64
_msvc_targetarch=x64

# you shouldn't need to change these unless your environment is weird or you know what you're doing
export CUDA_PATH=$(cygpath -sm "${_cuda_basepath}")/${_cuda_version}
export PATH=$PATH:$(dirname "$(cygpath -u "\\${_msvc_basepath}\\${_msvc_version}\bin\Host\\${_msvc_hostarch}\\${_msvc_targetarch}\cl.exe")")
export PATH=$PATH:$CUDA_PATH/bin
```

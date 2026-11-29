FROM fedora:rawhide

# Stunt Rally 3.3 official Linux archive.
# Mesa (r600) and ALSA come from Fedora. The archive's libGL is removed
# so /dev/dri uses this Mesa, not the Ubuntu 20.04 copy shipped beside the game.

RUN dnf install -y --setopt=install_weak_deps=False \
    alsa-lib \
    alsa-utils \
    mesa-dri-drivers \
    mesa-libGL \
    mesa-libEGL \
    libglvnd-glx \
    libX11 \
    libXext \
    libXcursor \
    libXi \
    libXrandr \
    libXinerama \
    libXxf86vm \
    libXt \
    libXaw \
    libXScrnSaver \
    libbsd \
    libpng \
    libwebp \
    lcms2 \
    openjpeg \
    libxkbcommon \
    libwayland-cursor \
    libwayland-egl \
    pulseaudio-libs \
    openal-soft \
    wget \
    xz \
    tar \
    && dnf clean all

RUN echo "downloading StuntRally-3.3-Linux.txz" \
    && stdbuf -oL -eL wget --progress=dot:mega --tries=5 --timeout=60 \
        -O /tmp/StuntRally-3.3-Linux.txz \
        https://downloads.sourceforge.net/project/stuntrally/3.3/StuntRally-3.3-Linux.txz \
    && magic=$(head -c 2 /tmp/StuntRally-3.3-Linux.txz | od -An -tx1 | tr -d ' \n') \
    && case "$magic" in \
         fd37|1f8b) ;; \
         *) echo "download is not xz or gzip (magic $magic)"; exit 1 ;; \
       esac \
    && mkdir -p /tmp/sr-src \
    && tar -xf /tmp/StuntRally-3.3-Linux.txz -C /tmp/sr-src \
    && rm /tmp/StuntRally-3.3-Linux.txz \
    && game=$(find /tmp/sr-src -name stuntrally3.sh -printf '%h\n' | head -n 1) \
    && test -n "$game" \
    && mkdir -p /opt/stuntrally \
    && find "$game" -mindepth 1 -maxdepth 1 -exec mv {} /opt/stuntrally/ \; \
    && rm -rf /tmp/sr-src \
    && find /opt/stuntrally -type f \( \
        -name 'libGL.so*' -o \
        -name 'libEGL.so*' -o \
        -name 'libgbm.so*' -o \
        -name 'libglapi.so*' -o \
        -name 'libGLdispatch.so*' -o \
        -name 'libGLX.so*' -o \
        -name 'libOpenGL.so*' \
    \) -delete \
    && find /opt/stuntrally -depth -type d -name dri -exec rm -rf {} \; \
    && chmod +x /opt/stuntrally/stuntrally3.sh \
    && if [ -f /opt/stuntrally/sr-editor3.sh ]; then chmod +x /opt/stuntrally/sr-editor3.sh; fi \
    && test -f /opt/stuntrally/stuntrally3.sh

WORKDIR /opt/stuntrally
ENTRYPOINT ["./stuntrally3.sh"]

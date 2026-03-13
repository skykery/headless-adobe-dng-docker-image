FROM debian:bookworm-slim

# Enable 32-bit architecture and install dependencies in one layer with cleanup
RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        wget \
        gnupg2 \
        software-properties-common \
        ca-certificates && \
    # Add WineHQ repo
    mkdir -p /etc/apt/keyrings && \
    wget -qO /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key && \
    echo "deb [signed-by=/etc/apt/keyrings/winehq-archive.key] https://dl.winehq.org/wine-builds/debian/ bookworm main" \
        > /etc/apt/sources.list.d/winehq.list && \
    apt-get update && \
    apt-get install -y --install-recommends winehq-stable && \
    apt-get install -y --no-install-recommends \
        xvfb \
        xauth \
        cabextract \
        libgl1 \
        libgl1-mesa-dri \
        libglu1-mesa && \
    # Remove packages only needed during setup
    apt-get purge -y software-properties-common && \
    apt-get autoremove -y && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/* /var/lib/dpkg/*-old /var/log/* && \
    # Remove Mesa hardware DRI drivers (keep only software rasterizer)
    find /usr/lib/x86_64-linux-gnu/dri/ -name '*.so' \
        ! -name 'swrast_dri.so' ! -name 'kms_swrast_dri.so' -delete 2>/dev/null; \
    find /usr/lib/i386-linux-gnu/dri/ -name '*.so' \
        ! -name 'swrast_dri.so' ! -name 'kms_swrast_dri.so' -delete 2>/dev/null; \
    # Remove Wine docs and man pages
    rm -rf /usr/share/doc /usr/share/man /usr/share/locale /opt/wine-stable/share/man; \
    true

# Wine environment
ENV WINEARCH=win64
ENV WINEPREFIX=/root/.wine
ENV WINEDEBUG=-all
ENV WINEDLLOVERRIDES="mscoree,mshtml="

# Combined: init Wine prefix + download/install DNG Converter + cleanup
# All in one layer so deletions actually save space
ARG DNG_URL=https://download.adobe.com/pub/adobe/dng/win/AdobeDNGConverter_x64_16_5.exe
RUN mkdir -p /tmp/xdg; chmod 700 /tmp/xdg; \
    # Start Xvfb and init Wine prefix
    Xvfb :99 -screen 0 1024x768x24 -nolisten tcp & \
    sleep 3; \
    XDG_RUNTIME_DIR=/tmp/xdg DISPLAY=:99 wine wineboot --init; \
    wineserver -w; \
    # Download and install DNG Converter
    wget -q -O /tmp/AdobeDNGConverter.exe "${DNG_URL}"; \
    XDG_RUNTIME_DIR=/tmp/xdg DISPLAY=:99 wine /tmp/AdobeDNGConverter.exe /VERYSILENT /NORESTART; \
    wineserver -w; \
    kill %1 2>/dev/null; true; \
    # Disable GPU processing (not available headless)
    mkdir -p "/root/.wine/drive_c/users/root/AppData/Roaming/Adobe/CameraRaw/GPU/Adobe DNG Converter"; \
    touch "/root/.wine/drive_c/users/root/AppData/Roaming/Adobe/CameraRaw/GPU/Adobe DNG Converter/TempDisableGPU2"; \
    # Cleanup: remove AI ModelZoo (not usable in Wine), installer, X locks, temp files
    rm -rf /root/.wine/drive_c/ProgramData/Adobe/CameraRaw/ModelZoo \
           /tmp/AdobeDNGConverter.exe \
           /tmp/.X99-lock /tmp/.X11-unix/X99 \
           /tmp/xdg \
           /root/.wine/drive_c/windows/installer \
           /root/.wine/drive_c/windows/temp/* \
           /root/.wine/drive_c/users/root/Temp/*; \
    true

# Copy entrypoint script
COPY convert.sh /usr/local/bin/convert-dng
RUN chmod +x /usr/local/bin/convert-dng

ENTRYPOINT ["/usr/local/bin/convert-dng"]

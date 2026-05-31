FROM ubuntu:22.04

LABEL maintainer="0xN404T"
LABEL description="Cloud Phone - Self-hosted Android Emulator"

# Prevent interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install base dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Core
    wget \
    curl \
    git \
    unzip \
    lzip \
    supervisor \
    qemu-kvm \
    iproute2 \
    socat \
    tzdata \
    # Java
    openjdk-17-jdk-headless \
    # Graphics
    libegl1 \
    libgl1-mesa-glx \
    libx11-6 \
    libxcomposite1 \
    libxdamage1 \
    libxext6 \
    libxfixes3 \
    libxrandr2 \
    libxtst6 \
    libpulse0 \
    libasound2 \
    # VNC (fallback)
    x11vnc \
    xvfb \
    # Utils
    nano \
    htop \
    net-tools \
    procps \
    && rm -rf /var/lib/apt/lists/*

# Android SDK version
ENV ANDROID_SDK_VERSION=11076708
ENV ANDROID_API_LEVEL=33
ENV ANDROID_ARCH=x86_64

# Set up Android SDK
ENV ANDROID_HOME=/opt/android-sdk
ENV ANDROID_AVD_HOME=/data
ENV PATH="${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools:${PATH}"

# Download and install Android SDK
RUN mkdir -p ${ANDROID_HOME}/cmdline-tools && \
    cd ${ANDROID_HOME}/cmdline-tools && \
    wget -q "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_SDK_VERSION}_latest.zip" \
         -O cmdline-tools.zip && \
    unzip -q cmdline-tools.zip -d latest && \
    rm cmdline-tools.zip && \
    mv latest/cmdline-tools/* latest/ 2>/dev/null || true && \
    rmdir latest/cmdline-tools 2>/dev/null || true

# Accept licenses and install Android packages
RUN yes | sdkmanager --licenses > /dev/null 2>&1 || true && \
    sdkmanager --update && \
    sdkmanager \
        "platform-tools" \
        "platforms;android-${ANDROID_API_LEVEL}" \
        "build-tools;34.0.0" \
        "system-images;android-${ANDROID_API_LEVEL};google_apis;${ANDROID_ARCH}" \
        "emulator"

# Install ARM translation (ndk_translation) for ARM64 app support
ARG NDK_TRANSLATION_REPO="Kaz205/vendor_google_proprietary_ndk_translation-prebuilt"
ARG NDK_TRANSLATION_REF="chromeos_guybrush"
RUN mkdir -p /opt/ndk-translation && \
    wget -q -O /tmp/ndk-translation.tar.gz \
        "https://codeload.github.com/${NDK_TRANSLATION_REPO}/tar.gz/refs/heads/${NDK_TRANSLATION_REF}" && \
    tar -xzf /tmp/ndk-translation.tar.gz -C /opt/ndk-translation --strip-components=1 && \
    rm /tmp/ndk-translation.tar.gz

# Install Magisk for root access
ARG MAGISK_VERSION="v27.0"
RUN mkdir -p /opt/magisk && \
    wget -q -O /opt/magisk/magisk.zip \
        "https://github.com/topjohnwu/Magisk/releases/download/${MAGISK_VERSION}/Magisk-${MAGISK_VERSION}.apk"

# Install MicroG (Google Play Services alternative)
ARG MICROG_VERSION="0.3.0.240913"
RUN mkdir -p /opt/microg && \
    wget -q -O /opt/microg/services-core.apk \
        "https://github.com/microg/GmsCore/releases/download/v${MICROG_VERSION}/com.google.android.gms-${MICROG_VERSION}.apk" || true

# Create AVD
RUN echo "no" | avdmanager create avd \
    -n android \
    -k "system-images;android-${ANDROID_API_LEVEL};google_apis;${ANDROID_ARCH}" \
    -d "pixel_6" \
    --force

# Copy configuration files
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY first-boot.sh /opt/scripts/first-boot.sh
COPY start-emulator.sh /opt/scripts/start-emulator.sh
COPY health-check.sh /opt/scripts/health-check.sh
COPY backup.sh /opt/scripts/backup.sh
COPY restore.sh /opt/scripts/restore.sh
COPY snapshot.sh /opt/scripts/snapshot.sh

# Make scripts executable
RUN chmod +x /opt/scripts/*.sh

# Create data directory
RUN mkdir -p /data /backups /extras

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=3 \
    CMD /opt/scripts/health-check.sh

# Expose ports
EXPOSE 5555 6080

# Volumes
VOLUME ["/data", "/backups"]

# Start supervisor
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]

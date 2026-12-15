FROM ubuntu:26.04

LABEL maintainer="messeb"

# Command line tools only
# https://developer.android.com/studio/index.html
ENV ANDROID_SDK_TOOLS_VERSION="17093898"
ENV ANDROID_SDK_TOOLS_CHECKSUM="c71a5ad028f8cd0ed744b0876beb0007f93d082a7ba3e215685bb2b6420da9d3"

ENV GRADLE_VERSION="9.9.4"

ENV ANDROID_HOME="/opt/android-sdk-linux"
ENV ANDROID_SDK_ROOT="$ANDROID_HOME"
ENV PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:/home/mobiledevops/.sdkman/candidates/gradle/current/bin"

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG="C.UTF-8"

# Add base environment
RUN apt-get -qq update \
    && apt-get -qqy --no-install-recommends install \
    apt-utils \
    build-essential \
    openjdk-21-jdk \
    openjdk-25-jdk \
    software-properties-common \
    libssl-dev \
    libffi-dev \
    python3-dev \
    cargo \
    pkg-config \
    libstdc++6 \
    libpulse0 \
    libglu1-mesa \
    openssh-server \
    zip \
    unzip \
    curl \
    lldb \
    git > /dev/null \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# The SDK build-tools (aidl, aapt2, zipalign) and platform-tools (adb) only exist
# as x86_64 binaries for Linux, and so does the aapt2 of Android Gradle Plugin < 9.5.
# Add the x86_64 runtime libraries, so that the arm64 image can run them via the
# emulation of the host (Rosetta or QEMU).
RUN if [ "$(dpkg --print-architecture)" = "arm64" ]; then \
    dpkg --add-architecture amd64 \
    && apt-get -qq update \
    && apt-get -qqy --no-install-recommends install \
    libc6:amd64 \
    libstdc++6:amd64 \
    zlib1g:amd64 > /dev/null \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*; \
    fi

# Architecture independent path to the default JDK
RUN ln -s "/usr/lib/jvm/java-25-openjdk-$(dpkg --print-architecture)" /usr/lib/jvm/default-jdk \
    && ln -s "/usr/lib/jvm/java-21-openjdk-$(dpkg --print-architecture)" /usr/lib/jvm/jdk-21
ENV JAVA_HOME="/usr/lib/jvm/default-jdk"

# Download and unzip Android SDK Tools
RUN curl -fsSL https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_SDK_TOOLS_VERSION}_latest.zip > /tools.zip \
    && echo "$ANDROID_SDK_TOOLS_CHECKSUM ./tools.zip" | sha256sum -c \
    && unzip -qq /tools.zip -d /tmp \
    && mkdir -p $ANDROID_HOME/cmdline-tools \
    && mv /tmp/cmdline-tools $ANDROID_HOME/cmdline-tools/latest \
    && rm -v /tools.zip

# Accept licenses
RUN mkdir -p $ANDROID_HOME/licenses/ \
    && echo "8933bad161af4178b1185d1a37fbf41ea5269c55\nd56f5187479451eabf01fb78af6dfcb131a6481e\n24333f8a63b6825ea9c5514f83c2829b004d1fee" > $ANDROID_HOME/licenses/android-sdk-license \
    && echo "84831b9409646a918e30573bab4c9c91346d8abd\n504667f4c0de7af1a06de9f4b1727b84351f2910" > $ANDROID_HOME/licenses/android-sdk-preview-license --licenses \
    && yes | sdkmanager --licenses

# Add folder for SDK files
RUN mkdir -p /home/mobiledevops/.android \
    && mkdir -p /home/mobiledevops/app \
    && touch /home/mobiledevops/.android/repositories.cfg

ENV HOME="/home/mobiledevops"
WORKDIR $HOME/app

# Install SDKMAN
RUN curl -fsSL "https://get.sdkman.io" | bash
SHELL ["/bin/bash", "-c"]

# Install Android packages
ADD packages.txt $HOME

# Update sdkmanager
RUN sdkmanager --update \
    && while read -r pkg; do PKGS="${PKGS}${pkg} "; done < $HOME/packages.txt \
    && sdkmanager $PKGS \
    && rm $HOME/packages.txt

# Install Gradle
RUN source "${HOME}/.sdkman/bin/sdkman-init.sh" \
    && sdk install gradle ${GRADLE_VERSION}

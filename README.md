![Android SDK Docker Image: build Android apps in any CI or on your own machine](docs/images/social-preview.png)

# Docker image for Android SDK

[![Build](https://github.com/MobileDevOps/android-sdk-image/actions/workflows/staging.yaml/badge.svg)](https://github.com/MobileDevOps/android-sdk-image/actions/workflows/staging.yaml)
[![Docker image version](https://img.shields.io/docker/v/mobiledevops/android-sdk-image?sort=semver&label=version)](https://hub.docker.com/r/mobiledevops/android-sdk-image/tags)
[![Docker pulls](https://img.shields.io/docker/pulls/mobiledevops/android-sdk-image)](https://hub.docker.com/r/mobiledevops/android-sdk-image)
[![License: MIT](https://img.shields.io/github/license/MobileDevOps/android-sdk-image)](LICENSE)

Docker image with the Android SDK, OpenJDK and Gradle, ready to build Android apps on your machine or in your CI pipeline.

## Quick start

Run this in the root folder of your Android project:

```sh
docker run --rm -v "$PWD:/home/mobiledevops/app" \
  mobiledevops/android-sdk-image:37.0.0 \
  ./gradlew assembleRelease
```

The build output is in your project folder, for example in `app/build/outputs/apk/release`. The container runs as `root`, so on a Linux host the created files belong to `root`.

## What's inside

| Component | Version |
|---|---|
| Ubuntu | 26.04 LTS |
| OpenJDK | 25 (default), 21 |
| Gradle | 9.9.4 |
| Android SDK Command-line Tools | 24.0 |
| Android SDK Build Tools | 37.0.0, 36.1.0 |
| Android SDK Platforms | 37.2, 37.0, 36.1, 36 |
| Android SDK Platform Tools | latest at build time (37.0.3 in image `37.0.0`) |

Git, curl, zip, Python 3, Cargo, LLDB and a C/C++ toolchain are also installed. The NDK and the Android Emulator are not included.

[packages.txt](packages.txt) lists all installed SDK packages. They also include the legacy Support Repository, Google Repository, Google Play services and the Google APIs add-on for API level 24.

### Tags

[Image tags](https://hub.docker.com/r/mobiledevops/android-sdk-image/tags) follow the version of the newest included Build Tools. `latest` points to the most recent release. Use a fixed version in your CI, so that a new release doesn't change your build.

## Use it in your CI

### GitHub Actions

```yaml
# .github/workflows/build.yaml
name: Build

on: push

jobs:
  build:
    runs-on: ubuntu-latest
    container: mobiledevops/android-sdk-image:37.0.0
    steps:
      - uses: actions/checkout@v7
      - run: ./gradlew assembleRelease
```

[Running jobs in a container](https://docs.github.com/en/actions/how-tos/write-workflows/choose-where-workflows-run/run-jobs-in-a-container)

### GitLab CI/CD

```yaml
# .gitlab-ci.yml
image: mobiledevops/android-sdk-image:37.0.0

stages:
  - build

release_build:
  stage: build
  script:
    - ./gradlew assembleRelease
```

[Docker executor](https://docs.gitlab.com/runner/executors/docker/) · [Example project](https://gitlab.com/mobiledevops/android-ci-demo)

### CircleCI

```yaml
# .circleci/config.yml
version: 2.1

jobs:
  build:
    docker:
      - image: mobiledevops/android-sdk-image:37.0.0
    steps:
      - checkout
      - run:
          name: Android build
          command: ./gradlew assembleRelease

workflows:
  build:
    jobs:
      - build
```

[Docker execution environment](https://circleci.com/docs/guides/execution-managed/using-docker/) · [Example project](https://github.com/mobiledevops/android-ci-demo)

### Travis CI

Travis CI can't run a job directly in a Docker image, so start the container yourself:

```yaml
# .travis.yml
services:
  - docker

script:
  - docker run --rm -v "$PWD:/home/mobiledevops/app" mobiledevops/android-sdk-image:37.0.0 ./gradlew assembleRelease
```

[Docker on Travis CI](https://docs.travis-ci.com/user/docker/) · [Example project](https://github.com/mobiledevops/android-ci-demo)

## Choose the Java version

The Gradle version in your `gradle/wrapper/gradle-wrapper.properties` determines the Java version you need:

| Gradle wrapper | Java | What to do |
|---|---|---|
| 9.1 or newer | 25 | Nothing, this is the default |
| 8.5 to 9.0 | 21 | Set `JAVA_HOME=/usr/lib/jvm/jdk-21` |
| Older than 8.5 | 17 | Use the older image tag `34.0.0-jdk17` (API level 34) |

For example, with `docker run`:

```sh
docker run --rm -e JAVA_HOME=/usr/lib/jvm/jdk-21 \
  -v "$PWD:/home/mobiledevops/app" \
  mobiledevops/android-sdk-image:37.0.0 \
  ./gradlew assembleRelease
```

## Add more SDK packages

The SDK licenses are already accepted. The Android Gradle Plugin therefore downloads missing Build Tools and platforms during the build.

To avoid the download in every build, create your own image:

```dockerfile
FROM mobiledevops/android-sdk-image:37.0.0

RUN sdkmanager "ndk;29.0.14206865" "platforms;android-35"
```

`sdkmanager --list` shows all available packages.

## Run it on arm64

The image is available for `linux/amd64` and `linux/arm64`. Docker selects the right one for your machine.

Google publishes some Linux tools only for x86_64: `aidl`, `zipalign`, `adb`, and the `aapt2` of Android Gradle Plugin versions below 9.5. The arm64 image contains the libraries for these tools, but your host has to emulate x86_64:

- **Docker Desktop:** works by default.
- **Linux on arm64:** install the emulation once with

  ```sh
  docker run --privileged --rm tonistiigi/binfmt --install amd64
  ```

## Development

| Command | Description |
|---|---|
| `make build` | Builds the image for your machine |
| `make test` | Builds the image and uses it to build the [sample app](test) |
| `make run` | Opens a shell in the image |
| `make social-preview` | Renders the [image](docs/images/social-preview.html) at the top of this page with Google Chrome |

Every pull request builds and tests the image on amd64 and arm64. Pushing a Git tag publishes the image to Docker Hub.

Contributions are welcome. Please read the [contributing guide](.github/CONTRIBUTING.md) and the [code of conduct](.github/CODE_OF_CONDUCT.md) first.

## License

[MIT](LICENSE)

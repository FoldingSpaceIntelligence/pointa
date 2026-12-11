fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## Android

### android validate_credentials

```sh
[bundle exec] fastlane android validate_credentials
```

Validate the Google Play service-account JSON without uploading anything

### android play_internal

```sh
[bundle exec] fastlane android play_internal
```

Build the signed global AAB and upload it to the Play internal testing track

### android play_upload

```sh
[bundle exec] fastlane android play_upload
```

Build the signed global AAB and upload it to a Play track without changing listing data

Example: fastlane android play_upload track:production release_status:draft

----


## iOS

### ios beta

```sh
[bundle exec] fastlane ios beta
```

Build a signed IPA and upload it to TestFlight once ios/ is present

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).

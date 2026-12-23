#!/usr/bin/env bash
# Verify the Google Play global AAB built for an official release.
# Usage: scripts/verify-global-aab.sh <aab> <bundletool-all.jar> <versionName> <versionCode>
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "usage: $0 <aab> <bundletool-all.jar> <versionName> <versionCode>" >&2
  exit 2
fi

aab="$1"
bundletool="$2"
expected_version_name="$3"
expected_version_code="$4"

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

[[ -f "$aab" ]] || fail "global AAB not found: $aab"
[[ -f "$bundletool" ]] || fail "bundletool jar not found: $bundletool"

# 1) The AAB must carry a real release signature (JAR signing block + verified payload).
if ! unzip -Z1 "$aab" | grep -E '^META-INF/[^/]+\.(RSA|DSA|EC)$' >/dev/null; then
  fail "global AAB has no META-INF signer block (unsigned or signing config missing)"
fi

sig_output="$(jarsigner -J-Duser.language=en -J-Duser.country=US -verify "$aab" 2>&1)" || {
  printf '%s\n' "$sig_output" >&2
  fail "jarsigner could not verify the global AAB"
}
if ! printf '%s\n' "$sig_output" | grep -q 'jar verified'; then
  printf '%s\n' "$sig_output" >&2
  fail "jarsigner did not report 'jar verified' for the global AAB"
fi

# 2) Read package/version from the artifact itself (protobuf manifest via bundletool),
#    never from build.gradle alone.
manifest="$(mktemp)"
trap 'rm -f "$manifest"' EXIT
java -jar "$bundletool" dump manifest --bundle "$aab" --module base > "$manifest"

grep -q 'package="com.pointa.app.global"' "$manifest" \
  || fail "global AAB package is not com.pointa.app.global"
grep -q "android:versionName=\"${expected_version_name}\"" "$manifest" \
  || fail "global AAB versionName does not match expected ${expected_version_name}"
grep -q "android:versionCode=\"${expected_version_code}\"" "$manifest" \
  || fail "global AAB versionCode does not match expected ${expected_version_code}"

# 3) When the official endpoint env is present, ensure it is encoded in global
#    BuildConfig and never present as plaintext in the bundle's dex files.
if [[ -n "${POINTAT_SERVER_URL:-}" ]]; then
  build_config="android/app/build/generated/source/buildConfig/global/release/com/pointa/app/BuildConfig.java"
  [[ -f "$build_config" ]] || fail "global BuildConfig.java is missing: $build_config"
  if grep -F 'DEFAULT_SERVER_URL_OBFUSCATED = ""' "$build_config" >/dev/null; then
    fail "global AAB is missing its encoded server URL"
  fi
  if grep -F -- "$POINTAT_SERVER_URL" "$build_config" >/dev/null; then
    fail "official server URL leaked into global BuildConfig"
  fi
  while IFS= read -r dex; do
    if unzip -p "$aab" "$dex" | strings | grep -F -- "$POINTAT_SERVER_URL" >/dev/null; then
      fail "official server URL leaked as plaintext into $dex"
    fi
  done < <(unzip -Z1 "$aab" | grep -E '^base/dex/classes[0-9]*\.dex$')
fi

actual_package="$(grep -oE 'package="[^"]+"' "$manifest" | head -1)"
actual_version_name="$(grep -oE 'android:versionName="[^"]+"' "$manifest" | head -1)"
actual_version_code="$(grep -oE 'android:versionCode="[^"]+"' "$manifest" | head -1)"
echo "global AAB verified: ${actual_package} ${actual_version_name} ${actual_version_code}; signature=jar verified"

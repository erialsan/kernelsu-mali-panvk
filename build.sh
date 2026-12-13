#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")" && pwd)
RELEASE_TAG="v2.0.0"
UPSTREAM_ZIP="panvk_faux123_universal_${RELEASE_TAG}.adpkg.zip"
UPSTREAM_URL="https://github.com/faux123/panvk-faux123-driver-ace/releases/download/${RELEASE_TAG}/${UPSTREAM_ZIP}"
UPSTREAM_SHA256="8f22191c20683d75e83bcd975a9263e1d24467a8ae8cc29df7d6b946ef425f1b"

CACHE_ZIP="${ROOT_DIR}/cache/${UPSTREAM_ZIP}"
STAGE_DIR="${ROOT_DIR}/build/stage"
OUT_ZIP="${ROOT_DIR}/dist/panvk-faux123-${RELEASE_TAG}-mt6789-sukisu.zip"

mkdir -p "${ROOT_DIR}/cache" "${ROOT_DIR}/dist"

if [ ! -f "${CACHE_ZIP}" ]; then
  curl -fsSL -o "${CACHE_ZIP}" "${UPSTREAM_URL}"
fi
printf '%s  %s\n' "${UPSTREAM_SHA256}" "${CACHE_ZIP}" | sha256sum -c -

for f in "${ROOT_DIR}"/module/*.sh; do
  sh -n "$f"
done
if grep -r $'\r' "${ROOT_DIR}/module/" >/dev/null 2>&1; then
  echo "ERROR: CRLF detected in module/" >&2
  exit 1
fi

rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}/system/vendor/lib64/hw/mt6789"
cp -a "${ROOT_DIR}/module/." "${STAGE_DIR}/"
chmod 0755 "${STAGE_DIR}/post-fs-data.sh" "${STAGE_DIR}/service.sh"

unzip -p "${CACHE_ZIP}" libvulkan_panfrost.so > "${STAGE_DIR}/system/vendor/lib64/hw/mt6789/vulkan.mali.so"
unzip -p "${CACHE_ZIP}" meta.json > "${STAGE_DIR}/meta.json"
chmod 0644 "${STAGE_DIR}/system/vendor/lib64/hw/mt6789/vulkan.mali.so" "${STAGE_DIR}/meta.json" "${STAGE_DIR}/LICENSE"

# Verify aarch64 ELF + Android HAL_MODULE_INFO_SYM (HMI)
SO="${STAGE_DIR}/system/vendor/lib64/hw/mt6789/vulkan.mali.so"
LC_ALL=C readelf -h "$SO" | grep -q "AArch64"
LC_ALL=C nm -D --defined-only "$SO" | grep -q " D HMI$"

rm -f "${OUT_ZIP}"
(cd "${STAGE_DIR}" && zip -r -9 "${OUT_ZIP}" .)

sha256sum "${OUT_ZIP}"
unzip -l "${OUT_ZIP}"

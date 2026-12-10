#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")" && pwd)
RELEASE_TAG="v1.6.0"
UPSTREAM_ZIP="mali-panvk-27.0.0-devel-r10.zip"
UPSTREAM_URL="https://github.com/JimVulkan/mali-panvk/releases/download/${RELEASE_TAG}/${UPSTREAM_ZIP}"
UPSTREAM_SHA256="7e97db4d79d81ec9461d1e0676b62a865561cb56e21c151693aa25ffbe749f1c"

CACHE_ZIP="${ROOT_DIR}/cache/${UPSTREAM_ZIP}"
STAGE_DIR="${ROOT_DIR}/build/stage"
OUT_ZIP="${ROOT_DIR}/dist/mali-panvk-${RELEASE_TAG}-r10-mt6789-sukisu.zip"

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
unzip -p "${CACHE_ZIP}" NOTICE.txt > "${STAGE_DIR}/NOTICE.txt"
chmod 0644 "${STAGE_DIR}/system/vendor/lib64/hw/mt6789/vulkan.mali.so" "${STAGE_DIR}/NOTICE.txt"

# Verify aarch64 ELF + Android HAL_MODULE_INFO_SYM (HMI)
SO="${STAGE_DIR}/system/vendor/lib64/hw/mt6789/vulkan.mali.so"
readelf -h "$SO" | grep -q "AArch64"
nm -D --defined-only "$SO" | grep -q " D HMI$"

rm -f "${OUT_ZIP}"
(cd "${STAGE_DIR}" && zip -r -9 "${OUT_ZIP}" .)

sha256sum "${OUT_ZIP}"
unzip -l "${OUT_ZIP}"

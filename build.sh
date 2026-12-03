#!/bin/bash
## Author: SuperManito
## License: MIT
## GitHub: https://github.com/SuperManito/LinuxMirrors
## Website: https://linuxmirrors.cn
##
## 构建脚本：校验源码并生成发布产物到 release/ 目录
## 用法：bash build.sh
## 说明：release/ 为本地构建输出目录，默认不纳入版本控制

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RELEASE_DIR="${ROOT_DIR}/release"
## 仅构建完整版 Linux 换源脚本
SOURCE_FILE="ChangeMirrors.sh"
OUTPUT_NAME="ChangeMirrors.sh"

mkdir -p "${RELEASE_DIR}"

## 清理旧的发布产物，避免残留非本次构建的文件
for old_file in "${RELEASE_DIR}"/*.sh; do
    [ -f "${old_file}" ] || continue
    old_name="$(basename "${old_file}")"
    if [[ "${old_name}" != "${OUTPUT_NAME}" ]]; then
        rm -f "${old_file}"
        echo "已清理：release/${old_name}"
    fi
done

source_file="${ROOT_DIR}/${SOURCE_FILE}"
if [[ ! -f "${source_file}" ]]; then
    echo "错误：找不到源文件 ${SOURCE_FILE}" >&2
    exit 1
fi
temp_file="$(mktemp)"
## 统一转换为 LF 换行，避免 CRLF 导致脚本无法在 Linux 上执行
sed 's/\r$//' "${source_file}" >"${temp_file}"
## 语法校验
if ! bash -n "${temp_file}"; then
    echo "错误：${SOURCE_FILE} 语法校验失败" >&2
    rm -f "${temp_file}"
    exit 1
fi
cp "${temp_file}" "${RELEASE_DIR}/${OUTPUT_NAME}"
chmod 755 "${RELEASE_DIR}/${OUTPUT_NAME}"
rm -f "${temp_file}"
echo "构建完成：release/${OUTPUT_NAME}"

echo "全部产物已生成：${RELEASE_DIR}"

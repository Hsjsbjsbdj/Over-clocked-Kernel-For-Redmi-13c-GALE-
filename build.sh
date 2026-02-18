#!/usr/bin/env bash
# ==========================================
# Android Kernel Build Script (CLEAN)
# Author: LTZ
# Environment: Ubuntu (proot / native)
# Toolchain: LLVM / Clang
# ==========================================

set -e
# ================================
# Error logging system
# ================================
LOG_DIR="$(pwd)/logs"
mkdir -p "$LOG_DIR"

ERR_LOG="$LOG_DIR/errors_$(date +%Y%m%d_%H%M%S).log"

# Capture only warnings and errors
exec 2> >(tee -a "$ERR_LOG")

echo "=============================="
echo " Error log: $ERR_LOG"
echo "=============================="
# ================================
# Clean inherited Termux environment
# ================================
unset CPATH
unset C_INCLUDE_PATH
unset CPLUS_INCLUDE_PATH
unset LIBRARY_PATH
unset LD_LIBRARY_PATH
unset PKG_CONFIG_PATH

# ================================
# PATH Linux puro (ajustado para encontrar ferramentas de build)
# ================================
export PATH=/usr/lib/ccache:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:${KERNEL_DIR}/tools/build

# ================================
# User / Host identity
# ================================
export KBUILD_BUILD_USER="PrintNotFound-Kali"
export KBUILD_BUILD_HOST="Termux-Dev"
export KBUILD_COMPILER_STRING="-Kali"

# ================================
# Build configuration
# ================================
export ARCH=arm64
export SUBARCH=arm64

export CC="ccache clang"
export LD=ld.lld

export LLVM=1
export LLVM_IAS=1

export CLANG_TRIPLE=aarch64-linux-gnu-
export CROSS_COMPILE=aarch64-linux-gnu-
export CROSS_COMPILE_ARM32=arm-linux-gnueabi-

# ================================
# Directories
# ================================
KERNEL_DIR="$(pwd)"
OUT_DIR="${KERNEL_DIR}/out"
DEFCONFIG="gale_defconfig"

# Threads
JOBS="$(nproc --all)"

# ================================
# ccache config (safe defaults)
# ================================
export CCACHE_DIR="$HOME/.ccache"
export CCACHE_COMPRESS=1
export CCACHE_COMPRESSLEVEL=6
export CCACHE_MAXSIZE=20G
export CCACHE_SLOPPINESS=time_macros

mkdir -p "$OUT_DIR"
ln -sf /usr/bin/cpio /root/android_kernel_xiaomi_gale/tools/build/cpio
# ================================
# Show toolchain info
# ================================
echo "=============================="
echo " Compiler info"
echo "=============================="
clang --version
echo
ccache -s || true
echo

# ================================
# Build
# ================================
echo "=============================="
echo " Defconfig: $DEFCONFIG"
echo "=============================="

make -C "$KERNEL_DIR" \
    O="$OUT_DIR" \
    ARCH=arm64 \
    CC="ccache clang" \
    LD=ld.lld \
    LLVM=1 \
    LLVM_IAS=1 \
    CLANG_TRIPLE=aarch64-linux-gnu- \
    "$DEFCONFIG"

echo
echo "=============================="
echo " Building kernel"
echo "=============================="

make -C "$KERNEL_DIR" \
    O="$OUT_DIR" \
    ARCH=arm64 \
    CC="ccache clang" \
    LD=ld.lld \
    LLVM=1 \
    LLVM_IAS=1 \
    CLANG_TRIPLE=aarch64-linux-gnu- \
    -j"$JOBS"

echo
echo "=============================="
echo " Build finished successfully!"
echo "=============================="

ccache -s || true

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
export KBUILD_BUILD_USER="Amegakure-Eric"
export KBUILD_BUILD_HOST="-LowLactencyEdition"
export KBUILD_COMPILER_STRING="-CacyOs"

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

mkdir -p tools/build
ln -sf /usr/bin/cpio "$(pwd)/tools/build/cpio"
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

    # ==========================================
    # PÓS-COMPILAÇÃO: Gerenciamento do Binário Final
    # ==========================================
    BOOT_IMG_DIR="${OUT_DIR}/arch/arm64/boot"

    echo "=============================="
    echo " Verificando imagens geradas..."
    echo "=============================="

    if [ -f "${BOOT_IMG_DIR}/Image.gz" ]; then
        echo " -> [SUCESSO] Kernel compilado: Image.gz encontrado!"

        # 1. Copia o kernel puro para a raiz para facilitar o acesso
        cp "${BOOT_IMG_DIR}/Image.gz" "${KERNEL_DIR}/Image.gz"

        # 2. Verifica se a árvore gerou DTBs separados para concatenar (Comum em MediaTek)
        # Se houver a pasta de dts com arquivos .dtb, junta tudo no Image.gz-dtb
        if [ -d "${BOOT_IMG_DIR}/dts/mediatek" ] && [ "$(ls -A ${BOOT_IMG_DIR}/dts/mediatek/*.dtb 2>/dev/null)" ]; then
            echo " -> Concatenando DTBs para gerar Image.gz-dtb..."
            cat "${BOOT_IMG_DIR}/Image.gz" "${BOOT_IMG_DIR}"/dts/mediatek/*.dtb > "${KERNEL_DIR}/Image.gz-dtb"
            cp "${KERNEL_DIR}/Image.gz-dtb" "${BOOT_IMG_DIR}/Image.gz-dtb"
            echo " -> [PRONTO] Arquivo gerado na raiz: Image.gz-dtb"
        else
            # Se não houver DTBs separados, cria uma cópia com o nome esperado pelo AnyKernel
            echo " -> DTBs separados não encontrados. Criando Image.gz-dtb como cópia direta do Image.gz..."
            cp "${BOOT_IMG_DIR}/Image.gz" "${KERNEL_DIR}/Image.gz-dtb"
            cp "${BOOT_IMG_DIR}/Image.gz" "${BOOT_IMG_DIR}/Image.gz-dtb"
            echo " -> [PRONTO] Arquivo gerado na raiz: Image.gz-dtb (clone do Image.gz)"
        fi

        echo "========================================================="
        echo " COMPILAÇÃO CONCLUÍDA COM SUCESSO!"
        echo " Os teus arquivos do Kernel estão na raiz do projeto:"
        echo " - ${KERNEL_DIR}/Image.gz"
        echo " - ${KERNEL_DIR}/Image.gz-dtb"
        echo "========================================================="
    else
        echo " -> [ERRO CRÍTICO] Image.gz não foi encontrado!"
        echo " Ocorreu alguma falha oculta na montagem final do binário."
        exit 1
    fi

echo "=============================="
echo " Verificando imagens geradas..."
echo "=============================="

if [ -f "${BOOT_IMG_DIR}/Image.gz" ]; then
    echo "-> Image.gz encontrada com sucesso!"

    # Se a árvore tiver gerado os arquivos DTB separados na pasta dts, vamos concatenar
    # para gerar o Image.gz-dtb que o AnyKernel3 ou o seu instalador procura:
    if [ -d "${BOOT_IMG_DIR}/dts/mediatek" ] && [ "$(ls -A ${BOOT_IMG_DIR}/dts/mediatek/*.dtb 2>/dev/null)" ]; then
        echo "-> Concatenando DTBs para criar Image.gz-dtb..."
        cat "${BOOT_IMG_DIR}/Image.gz" ${BOOT_IMG_DIR}/dts/mediatek/*.dtb > "${BOOT_IMG_DIR}/Image.gz-dtb"
        echo "-> Image.gz-dtb criada com sucesso!"
    else
        # Se não houver DTBs para concatenar, apenas criamos uma cópia renomeada do Image.gz
        # para enganar o script de empacotamento que exige esse nome exato
        echo "-> DTBs separados não encontrados. Criando link simbólico/cópia para Image.gz-dtb..."
        cp "${BOOT_IMG_DIR}/Image.gz" "${BOOT_IMG_DIR}/Image.gz-dtb"
    fi
else
    echo "ERRO FATAL: O arquivo kernel (Image.gz) não foi encontrado em ${BOOT_IMG_DIR}!"
    exit 1
fi

echo "=============================="
echo " Tudo pronto para o AnyKernel! "
echo "=============================="
ccache -s || true

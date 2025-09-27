#!/bin/bash
basepath=$(cd "$(dirname "$0")"; pwd)
echo "当前脚本目录: ${basepath}"

# 进入FFmpeg源码目录
cd "${basepath}/ffmpeg-8.0" || { echo "FFmpeg源码目录不存在！"; exit 1; }
echo "当前工作目录: $(pwd)"

# 配置pkg-config路径（优先本地x264）
export PKG_CONFIG_PATH="${basepath}/x264_install/lib/pkgconfig:${PKG_CONFIG_PATH}"
echo "PKG_CONFIG_PATH: ${PKG_CONFIG_PATH}"

# CUDA路径（必须与实际安装一致）
#CUDA_PATH="/c/Program Files/NVIDIA GPU Computing Toolkit/CUDA/v12.3"
CUDA_PATH="/c/cuda12"
echo "CUDA路径: ${CUDA_PATH}"

# 检查CUDA核心库
if [ ! -f "${CUDA_PATH}/lib/x64/nvcuvid.lib" ]; then
    echo "错误：未找到nvcuvid.lib，请检查CUDA安装！"
    exit 1
fi
if [ ! -f "${CUDA_PATH}/lib/x64/cudart.lib" ]; then
    echo "错误：未找到cudart.lib，请重新安装CUDA！"
    exit 1
fi

# 关键：configure参数必须严格用\连接，且\后无任何字符（包括空格）
./configure \
--prefix="${basepath}/ffmpeg-cuda-8.0_install" \
--enable-gpl \
--enable-libx264 \
--disable-static \
--enable-shared \
--extra-cflags="-I${basepath}/x264_install/include -I${CUDA_PATH}/include" \
--extra-ldflags="-L${basepath}/x264_install/lib -L${CUDA_PATH}/lib/x64" \
--enable-cuda \
--enable-cuvid \
--enable-nvenc \
--enable-nonfree \
--enable-libnpp \
--enable-decoder=h264_cuvid,hevc_cuvid,mpeg4_cuvid,vp9_cuvid \

# 编译（根据CPU核心数调整-j后的数字）
make -j8 || { echo "编译失败！"; exit 1; }

# 安装
make install || { echo "安装失败！"; exit 1; }

echo "编译完成！输出目录：${basepath}/ffmpeg-6.1.3_install"

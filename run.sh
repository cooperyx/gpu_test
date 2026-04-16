#!/bin/bash
set -e  # 出错立即停止执行

CURRENT_DIR=$(cd "$(dirname "$0")"; pwd)
REPO_DIR="${CURRENT_DIR}/gpu-burn"

echo "目标目录: $CURRENT_DIR"

# 1. 检查并克隆代码
if [ ! -d "$REPO_DIR" ]; then
    echo "正在克隆 gpu-burn..."
    git clone https://github.com/wilicc/gpu-burn "$REPO_DIR"
else
    echo "gpu-burn 已存在，跳过克隆。"
fi

# 2. 运行 Docker 进行编译和测试
# 优化点：挂载到 /workspace 而非根目录，避免系统文件冲突
echo "启动容器进行压测 (持续 60 秒)..."

docker run --rm \
    --gpus all \
    -v "$REPO_DIR":/workspace \
    -w /workspace \
    nvidia/cuda:12.0.1-devel-ubuntu22.04 \
    sh -c "make && ./gpu_burn -tc 60"

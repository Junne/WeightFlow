#!/bin/bash
# WeightFlow 项目生成脚本
# 使用: ./setup.sh

set -e

# 检查 xcodegen
if ! command -v xcodegen > /dev/null 2>&1; then
    echo "❌ xcodegen 未安装"
    echo "请运行: brew install xcodegen"
    exit 1
fi

# 切到 Code 目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR/Code"

echo "📦 生成 Xcode 项目..."
xcodegen generate

echo ""
echo "✅ WeightFlow.xcodeproj 生成成功!"
echo ""
echo "下一步:"
echo "  open WeightFlow.xcodeproj"
echo ""
echo "或者直接用 Xcode 打开 WeightFlow.xcodeproj"
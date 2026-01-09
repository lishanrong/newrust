#!/bin/bash

# 自动推送脚本
echo "=========================================="
echo "自动推送到 GitHub"
echo "=========================================="

cd /Users/a58/Desktop/rustdesk-master/rustdesk-master

# 使用包含token的URL
git remote set-url origin https://tongliu945-gif:ghp_cC2hI0dkw7aKS2kB2syAL0wxTHfQp12pp6XS@github.com/tongliu945-gif/newrust.git

echo ""
echo "正在推送..."
echo ""

# 推送
if git push -u origin main --force 2>&1; then
    echo ""
    echo "=========================================="
    echo "✅ 推送成功！"
    echo "=========================================="
    echo ""
    echo "🎯 立即访问你的仓库："
    echo "   https://github.com/tongliu945-gif/newrust"
    echo ""
    echo "📝 下一步："
    echo "   1. 点击 'Actions' 标签页"
    echo "   2. 启用工作流（如果需要）"
    echo "   3. 运行 'Build Custom Android APK'"
    echo "   4. 等待 15-20 分钟"
    echo "   5. 下载生成的 APK"
    echo ""
    
    # 恢复普通URL（安全起见）
    git remote set-url origin https://github.com/tongliu945-gif/newrust.git
    
    # 打开浏览器
    open "https://github.com/tongliu945-gif/newrust" 2>/dev/null || true
else
    echo ""
    echo "❌ 推送失败，请检查网络连接"
fi


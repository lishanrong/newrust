#!/bin/bash

# 推送脚本 - 使用 Personal Access Token
# Token: ghp_cC2hI0dkw7aKS2kB2syAL0wxTHfQp12pp6XS

echo "=========================================="
echo "推送代码到 GitHub"
echo "=========================================="
echo ""

# 设置 Git 使用 token
export GIT_ASKPASS_TOKEN="ghp_cC2hI0dkw7aKS2kB2syAL0wxTHfQp12pp6XS"

# 创建临时的 askpass 脚本
cat > /tmp/git-askpass-temp.sh << 'EOF'
#!/bin/bash
echo "$GIT_ASKPASS_TOKEN"
EOF

chmod +x /tmp/git-askpass-temp.sh
export GIT_ASKPASS=/tmp/git-askpass-temp.sh

# 推送
echo "正在推送到 https://github.com/tongliu945-gif/newrust.git ..."
echo ""

if git push -u origin main --force; then
    echo ""
    echo "=========================================="
    echo "✅ 推送成功！"
    echo "=========================================="
    echo ""
    echo "🎯 下一步："
    echo ""
    echo "1. 访问你的仓库："
    echo "   https://github.com/tongliu945-gif/newrust"
    echo ""
    echo "2. 点击 'Actions' 标签页"
    echo ""
    echo "3. 如果看到提示，点击 'I understand my workflows, go ahead and enable them'"
    echo ""
    echo "4. 选择 'Build Custom Android APK' 工作流"
    echo ""
    echo "5. 点击 'Run workflow' 按钮开始构建"
    echo ""
    echo "⏱️  构建约需 15-20 分钟"
    echo ""
    echo "📥 构建完成后在 'Artifacts' 部分下载 APK"
    echo ""
    echo "=========================================="
    
    # 打开浏览器
    if command -v open &>/dev/null; then
        echo ""
        read -p "是否在浏览器中打开 GitHub 仓库？(Y/n): " open_browser
        if [[ ! $open_browser =~ ^[Nn]$ ]]; then
            open "https://github.com/tongliu945-gif/newrust"
        fi
    fi
else
    echo ""
    echo "❌ 推送失败"
    echo ""
    echo "请检查："
    echo "1. Token 是否有效"
    echo "2. 网络连接是否正常"
    echo "3. 仓库权限是否正确"
fi

# 清理
rm -f /tmp/git-askpass-temp.sh


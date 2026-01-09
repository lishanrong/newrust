#!/bin/bash

echo "=========================================="
echo "RustDesk 定制版 - GitHub 部署助手"
echo "=========================================="
echo ""

# 检查是否已经有远程仓库
if git remote get-url origin &>/dev/null; then
    echo "✅ 已配置远程仓库："
    git remote get-url origin
    echo ""
    read -p "是否重新配置？(y/N): " reconfigure
    if [[ ! $reconfigure =~ ^[Yy]$ ]]; then
        echo "跳过配置，准备推送..."
    else
        read -p "请输入新的 GitHub 仓库地址 (https://github.com/用户名/仓库名.git): " repo_url
        git remote remove origin
        git remote add origin "$repo_url"
        echo "✅ 已更新远程仓库"
    fi
else
    echo "📝 请按照以下步骤操作："
    echo ""
    echo "1. 访问 https://github.com/new 创建新仓库"
    echo "2. 仓库名称建议：rustdesk-custom"
    echo "3. 选择 Private（私有）或 Public（公开）"
    echo "4. 不要初始化 README、.gitignore 或 license"
    echo ""
    read -p "请输入你的 GitHub 仓库地址 (https://github.com/用户名/仓库名.git): " repo_url
    
    if [ -z "$repo_url" ]; then
        echo "❌ 仓库地址不能为空"
        exit 1
    fi
    
    git remote add origin "$repo_url"
    echo "✅ 已配置远程仓库"
fi

echo ""
echo "📤 准备推送到 GitHub..."
git branch -M main

echo ""
read -p "是否现在推送代码到 GitHub？(Y/n): " push_now
if [[ ! $push_now =~ ^[Nn]$ ]]; then
    echo ""
    echo "正在推送代码..."
    
    if git push -u origin main; then
        echo ""
        echo "=========================================="
        echo "✅ 代码已成功推送到 GitHub！"
        echo "=========================================="
        echo ""
        echo "🎯 下一步操作："
        echo ""
        echo "1. 在浏览器中打开你的 GitHub 仓库"
        echo "2. 点击 'Actions' 标签页"
        echo "3. 如果看到提示，点击 'I understand my workflows, go ahead and enable them'"
        echo "4. 选择左侧的 'Build Custom Android APK' 工作流"
        echo "5. 点击右侧的 'Run workflow' 按钮"
        echo "6. 确保 'Upload Artifact' 已勾选"
        echo "7. 点击绿色的 'Run workflow' 开始构建"
        echo ""
        echo "⏱️  构建大约需要 15-20 分钟"
        echo ""
        echo "📥 构建完成后："
        echo "   - 进入 Actions 页面"
        echo "   - 点击最新的构建任务"
        echo "   - 在底部的 'Artifacts' 部分下载 APK"
        echo ""
        echo "📖 详细说明请查看 BUILD_GUIDE.md"
        echo "=========================================="
        
        # 尝试打开浏览器
        repo_url=$(git remote get-url origin)
        github_url="${repo_url%.git}"
        github_url="${github_url/git@github.com:/https://github.com/}"
        
        echo ""
        read -p "是否在浏览器中打开 GitHub 仓库？(Y/n): " open_browser
        if [[ ! $open_browser =~ ^[Nn]$ ]]; then
            if command -v open &>/dev/null; then
                open "$github_url"
            elif command -v xdg-open &>/dev/null; then
                xdg-open "$github_url"
            else
                echo "请手动访问: $github_url"
            fi
        fi
    else
        echo ""
        echo "❌ 推送失败"
        echo ""
        echo "可能的原因："
        echo "1. 需要配置 GitHub 认证"
        echo "2. 仓库地址错误"
        echo "3. 网络问题"
        echo ""
        echo "💡 解决方案："
        echo ""
        echo "方法 1 - 使用 HTTPS (推荐):"
        echo "  git config --global credential.helper cache"
        echo "  git push -u origin main"
        echo "  # 输入 GitHub 用户名和 Personal Access Token"
        echo ""
        echo "方法 2 - 使用 SSH:"
        echo "  # 配置 SSH 密钥后使用 git@github.com:用户名/仓库名.git"
        echo ""
        exit 1
    fi
else
    echo ""
    echo "⏸️  已取消推送"
    echo ""
    echo "稍后可以手动推送："
    echo "  git push -u origin main"
    echo ""
fi


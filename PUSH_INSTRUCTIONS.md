# 推送代码到 GitHub - 详细步骤

## 🔑 你的 GitHub Token（已创建）

```
ghp_cC2hI0dkw7aKS2kB2syAL0wxTHfQp12pp6XS
```

**重要：** 请妥善保存这个 token，只显示一次！

---

## 📤 推送代码（在终端中执行）

### 方法 1：命令行推送（推荐）

打开终端，依次执行：

```bash
# 1. 进入项目目录
cd /Users/a58/Desktop/rustdesk-master/rustdesk-master

# 2. 推送代码
git push -u origin main --force
```

当提示输入用户名和密码时：

```
Username for 'https://github.com': tongliu945-gif
Password for 'https://tongliu945-gif@github.com': ghp_cC2hI0dkw7aKS2kB2syAL0wxTHfQp12pp6XS
```

**注意：** 
- Username 输入：`tongliu945-gif`
- Password 输入你的 **token**（不是 GitHub 密码）：`ghp_cC2hI0dkw7aKS2kB2syAL0wxTHfQp12pp6XS`
- 输入密码时屏幕不会显示，直接粘贴按回车即可

---

### 方法 2：使用 GitHub Desktop（图形界面）

如果不习惯命令行：

1. 下载并安装 GitHub Desktop：https://desktop.github.com/
2. 打开 GitHub Desktop
3. File → Add Local Repository
4. 选择：`/Users/a58/Desktop/rustdesk-master/rustdesk-master`
5. 点击 "Publish repository"
6. 选择你的账号并推送

---

## ✅ 推送成功后

访问：https://github.com/tongliu945-gif/newrust

你应该能看到所有代码和文件已经上传。

---

## 🚀 下一步：触发 Android APK 构建

### 1. 启用 GitHub Actions

1. 访问：https://github.com/tongliu945-gif/newrust/actions
2. 如果看到提示，点击 **"I understand my workflows, go ahead and enable them"**

### 2. 运行构建

1. 点击左侧的 **"Build Custom Android APK"**
2. 点击右侧的 **"Run workflow"** 按钮
3. 确保 "upload-artifact" 已勾选
4. 点击绿色的 **"Run workflow"** 开始

### 3. 等待构建（15-20分钟）

- 可以实时查看构建日志
- 绿色 ✓ 表示成功
- 红色 ✗ 表示失败

### 4. 下载 APK

构建完成后：
1. 滚动到页面底部
2. 在 **"Artifacts"** 部分
3. 下载 `rustdesk-custom-android-apk.zip`
4. 解压得到 APK 文件

---

## 🔍 常见问题

### Q: 推送时提示 "Authentication failed"

**解决方案：**
1. 确认 token 没有过期（到期时间：Thu, Feb 5 2026）
2. 确认 token 有 `repo` 和 `workflow` 权限
3. 确认输入的是 token 而不是密码
4. 如果还不行，重新创建一个 token

### Q: 如何重新创建 Token？

1. 访问：https://github.com/settings/tokens/new
2. Note: `RustDesk Build Token`
3. 勾选权限：
   - ✅ `repo`（所有子项）
   - ✅ `workflow`
4. 点击 "Generate token"
5. 复制新的 token

### Q: GitHub Actions 构建失败？

1. 查看构建日志找到错误信息
2. 常见原因：
   - Rust 代码编译错误
   - Flutter 依赖问题
   - 网络下载超时
3. 可以点击 "Re-run jobs" 重试

---

## 📞 需要帮助？

如果遇到任何问题，请提供：
1. 错误信息截图
2. 你执行的命令
3. 构建日志（如果是 Actions 失败）

---

**祝构建成功！🎉**


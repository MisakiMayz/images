# images

MisakiMayz 的个人图床，使用 GitHub 公开仓库 + SSH 管理。所有图片统一存放在 `img/` 目录。

## 外链地址格式

把 `<文件名>` 换成 `img/` 里的实际文件名即可：

- jsDelivr CDN（推荐，Markdown 直接使用）：
  `https://cdn.jsdelivr.net/gh/MisakiMayz/images@main/img/<文件名>`
- GitHub Raw：
  `https://raw.githubusercontent.com/MisakiMayz/images/main/img/<文件名>`

## 本机上传

仓库已克隆到 `C:\Users\Administrator\Documents\Github\images`，上传脚本为 `upload.ps1`（自动复制文件、提交并推送到 `main`，输出 Markdown 链接）。

```powershell
# 上传单张，输出默认的 jsDelivr Markdown 链接
.\upload.ps1 .\photo.png

# 上传多张，并把 Markdown 链接复制到剪贴板
.\upload.ps1 .\a.png .\b.jpg -Copy

# 使用 GitHub Raw 链接
.\upload.ps1 .\photo.png -Raw

# 自定义提交信息
.\upload.ps1 .\photo.png -Message "add demo image"

# 只提交到本地，不推送
.\upload.ps1 .\photo.png -NoPush
```

- 文件名规则：`原名-内容哈希前 12 位.扩展名`，例如 `photo-a1b2c3d4e5f6.png`，自动避免重名。
- 相同内容重复上传不会产生新提交，脚本仍会输出可用链接。
- 仓库是公开的，请勿上传隐私或敏感图片（历史提交会保留已删除的内容）。

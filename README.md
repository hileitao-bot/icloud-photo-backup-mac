# iCloud 照片备份

独立 macOS 客户端，用于在 Mac 本地认证并下载 iCloud 照片和视频。

## 功能

- Apple ID 认证和 2FA 提交
- 选择本地下载目录
- 下载最近 100 个、最近 1000 个或全部
- 可跳过视频或 Live Photo
- 实时日志

## 内置工具

App 内置 `icloudpd` v1.32.3：

- 项目：https://github.com/icloud-photos-downloader/icloud_photos_downloader
- 文件：`icloudpd-1.32.3-macos-amd64`
- SHA256：`f47e30e76462c219d92856e6b955919ae9ffda89742ac1a8a35a35336c960965`

## 运行

App 已内置 `icloudpd`，不需要用户单独安装命令行工具。

```bash
cd iCloudPhotoSyncMac
swift run iCloudPhotoSyncMac
```

## 当前限制

- MVP 版本是手动下载，还没有定时任务。
- 分发给别人前需要做签名、 notarization 和更完整的安装包。

## 打包

当前仓库不跟踪 `.app` 和 `.build`。开发时可执行：

```bash
swift build
```

如需发布给非开发者，需要使用 Developer ID 签名并通过 Apple notarization。

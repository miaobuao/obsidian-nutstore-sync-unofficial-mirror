# 坚果云同步 · Obsidian 非官方镜像

由 miaobuao 个人维护。安装文件直接来自[坚果云官方正式版](https://github.com/nutstore/obsidian-nutstore-sync/releases/latest)，每小时检查更新。

在 SyncHub 的插件安装页面粘贴以下地址，选择从仓库文件安装。

https://gitee.com/miaobuao/obsidian-nutstore-sync-unofficial-mirror

[上游源码](https://github.com/nutstore/obsidian-nutstore-sync) · [同步记录](https://github.com/miaobuao/obsidian-nutstore-sync-unofficial-mirror/actions)

## 历史版本

在 SyncHub 中选择发行版安装，可从 [Gitee 发行版](https://gitee.com/miaobuao/obsidian-nutstore-sync-unofficial-mirror/releases) 选择已同步的正式版。每个版本的安装文件以附件为准。自动生成的源码压缩包来自镜像默认分支，可能与该版本不同。

## 同步配置

独立 GitHub 仓库的 Actions 使用 `GITEE_SSH_KEY` 推送最新版文件，使用 `GITEE_TOKEN` 创建 Gitee 发行版和上传附件。令牌缺失时只更新根目录。配置后手动运行工作流或等待每小时的定时任务即可补齐历史版本。

工作流检查插件 ID、版本号、文件大小及上游提供的 SHA-256。0.0.4 至 0.7.0 的部分附件缺少上游摘要。已存在的同名附件会保留，上传中断后下次运行会补齐缺少的文件。

# Discourse Plugins

Gap.do Discourse 插件集合。

| 目录 | 说明 |
|------|------|
| [`discourse-ip-watchlist/`](./discourse-ip-watchlist/) | IP 观察库与入组规则 |
| [`snowball/`](./snowball/) | Snowball 员工姓氏验证插件 |
| [`discourse-dating/`](./discourse-dating/) | 恋爱交友：匿名资料、匹配、点数解锁与匿名私信 |

## 安装方式（多插件仓库）

推荐把整个仓库克隆到 `$home/discourse-plugins-mono`，再把需要的插件目录复制到 `$home/plugins/`。
不要直接把仓库当插件目录使用，`plugins/` 下每一级应该对应一个独立插件。

在 `containers/app.yml` 的 `hooks.after_code` 中加入：

```yml
hooks:
  after_code:
    - exec:
        cd: $home
        cmd:
          - git clone https://github.com/discourse/docker_manager.git
          - rm -rf $home/discourse-plugins-mono
          - git clone https://github.com/gapdo-alt/discourse-plugin.git $home/discourse-plugins-mono
          - rm -rf $home/plugins/discourse-ip-watchlist $home/plugins/snowball $home/plugins/discourse-dating
          - cp -a $home/discourse-plugins-mono/discourse-ip-watchlist $home/plugins/discourse-ip-watchlist
          - cp -a $home/discourse-plugins-mono/snowball $home/plugins/snowball
          - cp -a $home/discourse-plugins-mono/discourse-dating $home/plugins/discourse-dating
```

然后：

```bash
cd /var/discourse
./launcher rebuild app
```

> 不要克隆到 `/tmp` 再用软链，重建后容易导致插件丢失或站点异常。

### 仅安装其中一个

下面每个代码块都是独立的，选择需要的那个替换上面的复制部分，不要把它们同时加进 `after_code`。

只装 IP Watchlist：

```yml
- rm -rf $home/discourse-plugins-mono
- git clone https://github.com/gapdo-alt/discourse-plugin.git $home/discourse-plugins-mono
- rm -rf $home/plugins/discourse-ip-watchlist
- cp -a $home/discourse-plugins-mono/discourse-ip-watchlist $home/plugins/discourse-ip-watchlist
```

只装 Snowball：

```yml
- rm -rf $home/discourse-plugins-mono
- git clone https://github.com/gapdo-alt/discourse-plugin.git $home/discourse-plugins-mono
- rm -rf $home/plugins/snowball
- cp -a $home/discourse-plugins-mono/snowball $home/plugins/snowball
```

只装 恋爱交友：

```yml
- rm -rf $home/discourse-plugins-mono
- git clone https://github.com/gapdo-alt/discourse-plugin.git $home/discourse-plugins-mono
- rm -rf $home/plugins/discourse-dating
- cp -a $home/discourse-plugins-mono/discourse-dating $home/plugins/discourse-dating
```

### 恋爱交友额外说明

- **华为员工验证**：复用 `snowball` 插件的验证结果，因此需要验证“华为”公司时，请在同一个配置里也安装并复制 `snowball/`。只装 `discourse-dating` 也能运行，但“华为”选项无法通过校验。
- **照片存储**：用户照片保存在容器 `/shared/dating_photos`（对应 Discourse Docker 的持久化 shared 卷），不经过默认上传器。备份、迁移或重建时请保留该目录；可用环境变量 `DATING_PHOTO_STORAGE_ROOT` 覆盖位置。
- **中转机器人**：第一次匿名私信时会自动创建 `hongxian_bot`（显示名“红线小邮差”），请不要手动删除或停用该账号。
- **设置与界面**：`dating_enabled` 默认开启；其他规则以 `dating_` 开头，可在“管理员 → 设置 → 插件”调整。登录后入口为“恋爱交友”，管理员举报页在“管理员 → 插件 → 恋爱交友”。

更多说明见各插件目录内 README。

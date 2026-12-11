# 代理与「机器人验证」

## 现象

```
ERROR: [youtube] Xxxx: Sign in to confirm you're not a bot.
```

或下载脚本表现为 `!! 取标题失败 <BV号>`。

## 原因

**当前代理节点的出口 IP 被 YouTube 拉黑了。换一个出口节点即可恢复，不需要登录 / cookies。**

## 通用对策

任何带本地 HTTP 代理端口的客户端都适用，把地址填进 `DL_PROXY` 环境变量即可：

```bash
export DL_PROXY="http://127.0.0.1:<你的代理端口>"
```

脚本会自动把它传给 yt-dlp 的 `--proxy`。

## 切换节点（Clash / sing-box 等兼容客户端）

如果客户端暴露了 Clash 兼容的控制接口（clash_api），可以在不重启客户端的情况下切节点。接口路径与本机端口由客户端自身决定，**先确认端口再操作**：

```bash
# 1. 找客户端在监听哪个端口
netstat -ano | grep LISTENING

# 2. 逐个探测哪个是控制口（返回 version 的那个）
curl -s http://127.0.0.1:<端口>/version

# 3. 列出所有代理组和节点
curl -s http://127.0.0.1:<控制端口>/proxies

# 4. 测试某个节点对 youtube.com 的延迟
curl -s "http://127.0.0.1:<控制端口>/proxies/<节点名>/delay?timeout=6000&url=https%3A%2F%2Fwww.youtube.com%2F"

# 5. 切到指定节点
curl -X PUT "http://127.0.0.1:<控制端口>/proxies/<代理组名>" \
  -H "Content-Type: application/json" \
  -d '{"name":"<节点名>"}'
```

注意：

- 节点名常含 emoji 和 `|`，放进 URL 时必须 URL-encode。
- 代理组名一般是 `节点选择` / `GLOBAL` / `自动选择` 这类，由客户端决定。
- 客户端配置文件可能是加密的，读不了就靠上面这套 API。

## 节点选择经验

- 优先选离目标站点近、带宽稳定的节点。
- 不同地区节点被限流的概率不同，某个节点报机器人验证时直接换，不要反复重试。
- 美洲 / 日本节点被限流的概率通常高于亚洲其他地区（因地理位置不同，实际情况以自己测为准）。

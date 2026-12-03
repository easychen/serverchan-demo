# 更新记录

记录本仓库各语言示例的变更。

---

## 2026-12-03 — 支持 Server酱 Max

全部 11 种示例改为**按 SendKey 前缀自动选择推送入口**，与
[serverchan-sdk 1.2.0](https://github.com/easychen/serverchan-sdk) 逻辑一致：

| SendKey 形态 | 平台 | 请求地址 |
|---|---|---|
| `scx-<uid>-<token>` | Server酱 Max | `https://<uid>.max.ft07.com/<key>.send` |
| `sctp<uid>t<token>` | Server酱³ (SC3) | `https://<uid>.push.ft07.com/send/<key>.send` |
| 其余（`SCT…`） | Server酱 Turbo | `https://sctapi.ftqq.com/<key>.send` |

Max 的 Key 区分大小写，各语言均不做大小写转换；前缀对但格式非法时直接报错，不静默回落到 Turbo 入口。

### 顺带修掉的既有 bug

这些问题与 Max 无关，但会直接影响示例能否运行：

| 语言 | 问题 |
|---|---|
| **C#** | `url` 变量从未声明，该示例此前**根本无法编译** |
| **C** | 读 `.env` 时把行尾换行带进了 Key，拼出的 URL 非法；`response` 缓冲区未初始化，输出带乱码 |
| **Shell** | 用 `$PWD/../.env` 读配置，依赖调用者所在目录；改为按脚本自身位置定位 |
| **Dart** | 见下 |
| **Node** | `console.log("url", url)` 会把含 SendKey 的完整地址打到标准输出，已删除 |

**Dart 的两个问题**：

1. `dart_dotenv` 的 `get()` 只查内存里的 `_env` map，必须先调 `getDotEnv()` 才会读文件。
   原写法少调了这一步，`_env` 永远是空 Map，**永远读不到值**。而且 `?? ''` 之后再用
   `if (key != null)` 判断，失败时不提示，会带着空 Key 发请求（表现为 403）。
2. `dart_dotenv` 只有 2 个版本、最后发布于 **2021-08**，确实不适合继续用。
   已换成持续维护的 [`dotenv` 4.2.0](https://pub.dev/packages/dotenv)（116.7K 月下载、129 个包依赖），
   一次 `load()` 即可。同时把 `pubspec.yaml` 的 SDK 约束从过时的 `^2.12.0` 提到 `>=3.0.0 <4.0.0`。

### 依赖升级

| 语言 | 改动 | 结果 |
|---|---|---|
| Rust | `reqwest` 0.11 → 0.12（改用 `rustls-tls`，不再引入 openssl 链）、`tokio` 升级、`dotenv` → `dotenvy`、`regex` 升级 | **18 个 RUSTSEC 告警 → 0** |
| Node | 移除多余的 `https` 依赖（代码用的是 Node **内置**模块，npm 上同名包与此无关）、`dotenv` 16.3 → 17.4 | `npm audit` 0 漏洞 |
| Dart | `http` 0.13.5 → 1.6.0（0.13 已停维护） | 调用方式不变 |
| C# | 目标框架 `net6.0` → `net8.0`（net6.0 已于 2024-11 结束支持） | 编译 0 警告 0 错误 |

`dotenv` 换 `dotenvy` 的原因：`dotenv` 有 RUSTSEC-2021-0141 且官方**无修复版本**，
`dotenvy` 是 RustSec 推荐的社区维护分支，API 完全一致。

### 验证

**11 种语言 × 5 把 Key 全部推送成功**（SCT 主 / SCT APP / SC3 主 / SC3 APP / Max），
每种语言都做了编译或语法检查，并实际发消息确认返回 `code=0`。

> Max **没有** APP Key 概念（服务端只有 `scx-`），所以是 5 把 Key。

---

## 2024-10-01 — 兼容 Server酱³

- 全部实例支持 Server酱³（SC3）的 `sctp` Key
- 后续补充：`sctp` Key 支持大小写

## 初始版本

- 支持 Server酱 Turbo（SCT）

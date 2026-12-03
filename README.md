# Server酱多语言调用实例

> 2026-12-03 更新，全部实例均已兼容 **Server酱 Max**、[Server酱³](https://sc3.ft07.com) 与 Server酱 Turbo。
> [多语言SDK](https://github.com/easychen/serverchan-sdk)也已经上线。
> 本次改动明细见 [CHANGELOG.md](CHANGELOG.md)。

借助于 GPT 我们编写了多种语言的Server酱调用实例。包括

- C
- C#
- Dart
- Go
- Java
- NodeJS
- PHP
- Python
- Rust
- Shell
- Swift

## 如何自动适配不同版本

所有实例都会**根据 SendKey 的前缀自动选择推送入口**，不需要改任何代码：

| SendKey 形态 | 平台 | 实际请求地址 |
|---|---|---|
| `scx-<uid>-<token>` | Server酱 Max | `https://<uid>.max.ft07.com/<sendkey>.send` |
| `sctp<uid>t<token>` | Server酱³ (SC3) | `https://<uid>.push.ft07.com/send/<sendkey>.send` |
| 其余（`SCT…`） | Server酱 Turbo | `https://sctapi.ftqq.com/<sendkey>.send` |

- Max 的 Key **区分大小写**，实例里不做任何大小写转换。
- Key 以 `scx-` / `sctp` 开头但格式非法时会直接报错，**不会**静默回落到 Turbo 入口。

## 测试方式 

将`.env.example`改名为`.env`，填入sendkey，即可测试。所有示例都会自动读取上一级目录的 `.env`。

### 运行命令

- php send.php
- node send.js
- python send.py
- java Main.java
- go run main.go
- cargo run
- bash send.sh
- swift main.swift
- dart run main.dart
- gcc main.c -o main -lcurl && ./main
- dotnet run（在 `csharp/` 目录下）

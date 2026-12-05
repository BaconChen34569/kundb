# 演示与验收 SQL

服务端启动后（默认 `127.0.0.1:8020`），按顺序把 SQL 发给服务端即可。
所有脚本均为纯 SQL，统一 UTF-8 / LF，不含真实业务数据。

## 答辩演示（推荐入口）

| 文件 | 覆盖范围 |
|---|---|
| `demo_defense.sql` | 一份脚本演完《开发要求》中可由 SQL 演示的 16 个点：必选 6 组、可选加分 4 项、附加功能 1 全部 6 项，并体现 SQL 规范与索引动态维护。共 10 幕、77 条 SQL，零 Python。 |

执行：

```bash
python test_client.py < sql/demo_defense.sql
```

也可把各幕语句复制到 Qt 客户端或任意 MySQL 客户端逐个执行，边跑边讲。
C/S 分离、远程访问与崩溃恢复不在脚本内，答辩时现场操作演示。

脚本开头 `DROP DATABASE demo` 首次报「库不存在」；若此前已建过 app 用户，
第 6 幕 `CREATE USER` 报「用户已存在」。两条均属正常，忽略即可。

## 开发期验收用例（保留备查）

| 文件 | 覆盖范围 |
|---|---|
| `acceptance.sql` | 基础 DDL / DML、查询与结果集验收 |
| `acceptance_app.sql` | 应用层受限账号用例 |
| `acceptance_filemgmt.sql` | 文件与数据管理相关用例 |
| `acceptance_wal_ts.sql` | WAL 与表空间相关用例 |
| `crash_recovery_demo.sql` | 崩溃恢复演示脚本 |
| `crash_recovery_verify.sql` | 崩溃恢复结果校验 |

> 这些是开发过程中积累的验收用例，答辩演示不使用，
> 也不计入团队代码工作量与可答辩代码范围。
> 执行前请备份 `kundb-data/`；部分用例会建库、建表或触发 CHECKPOINT。
> SQL 语法速查与已知限制见官网文档中心。

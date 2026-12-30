# ADR 0001：简化版 DDD 分层架构

日期：2026-12-30
状态：已接受

## 背景

项目由 cheetah `ddd` 模板生成，需要在保持中小型项目简单性的前提下，让业务逻辑与技术实现解耦、便于测试和演进。

## 决策

采用三层简化 DDD：

```text
internal/interfaces  ->  internal/domain  <-  internal/infrastructure
（HTTP/DTO）              （实体/仓储接口）      （GORM 实现）
```

关键决策：

1. **依赖倒置**：仓储接口定义在 `internal/domain/<aggregate>/repository.go`，由 `internal/infrastructure/persistence/<aggregate>/repository.go` 实现。domain 不依赖任何具体技术。
2. **简化 DDD**：保留聚合根、实体、仓储接口，不引入值对象、领域事件和事件总线。聚合间通过服务协调。
3. **手动依赖注入**：装配只发生在 `internal/server` 与 `cmd/app`，不引入 wire/dig 等依赖注入框架。
4. **技术栈**：Gin（HTTP）、GORM + SQLite/MySQL（持久化）、Cobra（CLI）、Viper（配置）、Zap（日志）。
5. **统一响应**：HTTP 层统一返回 200，业务结果通过 `internal/pkg/response` 的 code/message/data 表达。
6. **架构守护**：分层依赖方向由 `scripts/check-layers.sh` 检查，`make verify` 强制执行。

## 后果

- 新增聚合时需要同时维护 entity/repository/service 与 persistence 实现、mapper，样板代码略多，换来的是 domain 可独立测试。
- 依赖方向被机器检查，防止架构腐化；修改分层前应先新增 ADR 说明理由。

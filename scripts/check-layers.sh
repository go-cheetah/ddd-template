#!/bin/sh
# DDD 分层依赖方向检查：interfaces -> domain <- infrastructure
# 供 make verify 调用，违反规则时给出可执行的修复提示。
set -e

MODULE=$(go list -m)
fail=0

# 规则 1：domain 层不得依赖 infrastructure / interfaces / server
bad=$(go list -deps ./internal/domain/... 2>/dev/null | grep -E "^${MODULE}/internal/(infrastructure|interfaces|server)/" || true)
if [ -n "$bad" ]; then
  echo "违规：domain 层依赖了以下包（domain 必须保持纯净，仓储接口只在 domain 定义）："
  echo "$bad" | sed 's/^/  /'
  fail=1
fi

# 规则 2：interfaces 层不得直接依赖 infrastructure
bad=$(go list -deps ./internal/interfaces/... 2>/dev/null | grep -E "^${MODULE}/internal/infrastructure/" || true)
if [ -n "$bad" ]; then
  echo "违规：interfaces 层直接依赖了 infrastructure（应通过 domain 仓储接口交互）："
  echo "$bad" | sed 's/^/  /'
  fail=1
fi

if [ "$fail" -ne 0 ]; then
  echo "分层检查未通过。依赖方向：interfaces -> domain <- infrastructure"
  exit 1
fi

echo "分层检查通过。"

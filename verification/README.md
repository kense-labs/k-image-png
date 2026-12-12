# 有限域契约验证

- 实现提交 `3f4b0ed0cb2661a5105c384e59a4dbf76e61bd2d`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为8 位非隔行灰度、灰度加透明度、RGB、RGBA，校验块 CRC、zlib 和数据长度。支持连续多 IDAT、五种滤波、sRGB 意图和 gAMA 原值。不支持索引色、tRNS、ICC 或动画，不做颜色转换。尺寸每轴 1–65535，输入和含行标记解压缓冲各至多 64 MiB，输出预算按像素字节计。
- [独立判据及枚举](model.k) 生成 450 个观察值，期望为真的有 128 个，为假的有 322 个。
- 输入边界为头部宽高 0–4、颜色类型 0、2、4、6、3、7，预算差 -1–1，独立通道表判断尺寸、类型和失败保留。端到端覆盖五种滤波、透明像素、单像素灰度、元数据、CRC 损坏、非法滤波与全部截断前缀。
- 契约文件 SHA-256 为 `0959fb4b0625519c1c8cd0de244c12f6625ecb91030442138c86f9af5e8411b8`。

## 结果

```text
states: 899 generated, 450 distinct, 0 left on queue, depth 2
actions (times enabled): Done=449 Evaluate=449
VERDICT: PASS
states: 901 generated, 451 distinct, 0 left on queue, depth 2
actions (times enabled): Done=450 Evaluate=450
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `n > limit || n + height` 改为 `n >= limit || n + height` 后，第 109 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

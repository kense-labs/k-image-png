# 无损图片设计

## 责任范围

在图片格式场景中处理像素块或图像文件，仅负责无损图片，向调用方交付图像及元信息。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/image.md)。

## 技术路径

- 建议采用独立设计。先核对 gfx 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「[k-io-buffer](https://github.com/kense-labs/k-io-buffer)」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `decode_png` 时的约束为「异常尺寸在分配前拒绝」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。

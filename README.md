# k-image-png

K1402 · 无损图片 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

8 位非隔行灰度、灰度加透明度、RGB、RGBA，校验块 CRC、zlib 和数据长度。支持连续多 IDAT、五种滤波、sRGB 意图和 gAMA 原值。不支持索引色、tRNS、ICC 或动画，不做颜色转换。尺寸每轴 1–65535，输入和含行标记解压缓冲各至多 64 MiB，输出预算按像素字节计。

## 架构与安装

根门面 [`image_png.k`](image_png.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import image_png;`：

```sh
k add kense-labs/k-image-png --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](image_png.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：头部宽高 0–4、颜色类型 0、2、4、6、3、7，预算差 -1–1，独立通道表判断尺寸、类型和失败保留。端到端覆盖五种滤波、透明像素、单像素灰度、元数据、CRC 损坏、非法滤波与全部截断前缀。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

# k-image-png

K1402 · 无损图片 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

8 位非隔行灰度、灰度加透明度、RGB、RGBA，校验块 CRC、zlib 和数据长度。支持连续多 IDAT、五种滤波、sRGB 意图和 gAMA 原值。不支持索引色、tRNS、ICC 或动画，不做颜色转换。尺寸每轴 1–65535，输入和含行标记解压缓冲各至多 64 MiB，输出预算按像素字节计。

## 使用与验证

在消费项目运行 `k add kense-labs/k-image-png` 和 `k lock`，然后在源码中使用 `import image_png;`。

[实现](image_png.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

头部宽高 0–4、颜色类型 0、2、4、6、3、7，预算差 -1–1，独立通道表判断尺寸、类型和失败保留。端到端覆盖五种滤波、透明像素、单像素灰度、元数据、CRC 损坏、非法滤波与全部截断前缀。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。

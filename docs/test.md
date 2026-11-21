# 性能排查记录
## 测试环境
   - Flutter Profile 模式
   - 设备实际刷新率：60Hz
   - 使用 FrameTiming 采集帧数据
## 排查过程
   - Build / Layout / Raster 分析
   - GridView 与按钮重建分析
   - AnimatedRotation 绘制开销分析
   - RepaintBoundary 对照测试
   - Timeline 动画阶段标记
   - GC 与 VSync 开销排查
## 目前结论
   - Build 和 Raster 均存在偶发尖峰。
   - 慢帧不一定发生在动画期间。
   - RepaintBoundary 有一定改善迹象，但尚未确定具体贡献。
    - 暂未找到稳定复现的性能瓶颈。
## 遗留问题
   - 偶发慢帧原因尚未确定。
   - 不同测试条件下性能表现存在波动。
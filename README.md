<p align="center">
    <img src="image/bottle.svg" width="20">   
</p>
<p align="center">   
<b>WaterSort<b>
</p>  
<p align="center"> 
    <img src="https://img.shields.io/badge/Flutter-Framework-02569B" />
    <img src="https://img.shields.io/badge/Dart-Language-0175C2" />
</p>

<p align="center">
    这是一个简单的倒水游戏，游戏画面完全由Flutter组件构建🤓
</p>

## 游戏画面 

<div align="center">
<img src="image/gamePage.png" height="300px"></img>
<img src="image/levelPage.png" height="300px"></img>
<img src="image/inGamePage.png" height="300px"></img>
</div>

## 游戏玩法

-  点击瓶子选择水源。
-  选择目标瓶子进行倒水。
-  按照游戏规则整理不同颜色的液体。
-  完成所有瓶子的颜色分类即可通关。

<div align="center">
<img src="image/game.gif" height="300px"></img>
</div>

## 已经实现的内容 

-   📱自适应布局
-   重置与撤回操作
-   💡提示和自动功能
-   简单的倒水动画
-   📑保存通关进度
   
## 技术亮点
**自适应布局**：根据可用屏幕空间动态计算棋盘排布。<br>
**自定义动画**：利用 Flutter 动画 API 与 CustomPainter 实现倒水动画效果。<br>
**解谜器**：实现游戏状态搜索，用于提示以及自动演示解谜过程。<br>
**状态管理**：处理游戏状态切换、撤销操作与异步任务同步。<br>

## 如何开始

### **快速开始**
获取已经打包好的版本: [下载 APK（v1.0.0）](https://github.com/muke-wq/-water-sort/releases/latest)

### **构建**
#### 环境要求
你需要拥有这些工具:

- Flutter SDK 3.35.6+
- Dart SDK 3.9.2 (随 Flutter 提供)
- Git
- Android SDK(构建 apk)
    
#### 拉取仓库
```
git clone https://github.com/muke-wq/-water-sort.git water-sort
cd water-sort
```

#### 安装依赖
```
flutter pub get
```

#### 运行应用
连接你的可调试设备，或使用模拟器:
```
flutter devices
```
启动应用:
```
flutter run
```

#### 打包 APK
构建正式版 APK：
```
flutter build apk --release
```
生成的 APK 文件路径：
```
build/app/outputs/flutter-apk/app-release.apk
```


## License
![License](https://img.shields.io/badge/License-MIT-green)  

This project is licensed under the MIT License. <br>
See [LICENSE](LICENSE) for details. <br>

Third-party resources are subject to their respective licenses. <br>
See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). <br>

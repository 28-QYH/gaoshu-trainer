# 高数训练 · 高数上册方法训练系统（安卓 App）

把「[高数上册 · 方法训练系统](https://37o0ekfigx1numzymjk.traesite.cn/)」整站离线封装成安卓应用：断网可用，学习进度保存在手机本地。

![预览](docs/preview.png)

## 下载安装

[下载 APK（v1.0）](https://github.com/28-QYH/gaoshu-trainer/releases/latest/download/GaoshuTrainer-v1.0.apk)

- 系统要求：Android 7.0（API 24）及以上
- 安装时允许「未知来源」应用

## 功能

- 整站内置（2.7MB 单文件 HTML，零外部依赖），完全离线
- 打印 / 存为 PDF（走系统打印服务）
- 导出 / 导入学习数据（JSON，走系统文件选择器）
- 明 / 暗 / 护眼主题，状态栏与导航栏颜色跟随
- 自适应图标（Android 8+），靛蓝底 ∫ dx

## 结构

```
app/                       原生壳工程
  src/.../MainActivity.java  WebView 本地 https 源加载 + 原生桥（打印/文件/主题）
  assets/www/index.html      网站快照
  res/                       图标、主题
scripts/
  icon.ps1                   图标生成（PowerShell + System.Drawing）
  build_apk.sh               构建、签名的完整流程
  attach_dex.ps1             向 APK 写入 classes.dex / 页面资源
```

## 重新构建

需要以下本地组件（路径见 `scripts/build_apk.sh` 顶部变量）：

| 组件 | 版本 | 用途 |
| --- | --- | --- |
| JDK | 21 | javac / keytool |
| Android build-tools | 34 | aapt2 / zipalign / apksigner |
| Android build-tools | 36 | d8（新版才能处理 JDK 21 的字节码） |
| Android platform | android-34 | android.jar |
| PowerShell | 5.1+ | 图标生成、资源打包 |

```bash
bash scripts/build_apk.sh
```

签名密钥（`build/keystore.jks`）不进仓库。升级安装必须沿用同一密钥，请自行备份。

## 说明

- 内容是 2026-12-06 的网站快照，网站后续更新不会自动同步进 App。
- 仅供个人学习使用。
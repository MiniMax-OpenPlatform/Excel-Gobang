# Excel Web App

一个使用 webview 技术构建的桌面应用程序，提供 Excel 风格的用户界面。

> **开发说明**：本项目使用 **MiniMax-M2** AI 助手开发完成。

## 快速开始

### Mac 用户
双击 `启动Excel应用.command` 文件即可启动。

### Windows 用户
双击 `启动Excel应用.bat` 文件即可启动。

> 首次运行会自动创建虚拟环境并安装依赖（约 30-60 秒），请耐心等待。

## 功能特性

- 🖥️ 桌面应用体验 - 在独立窗口中运行
- 📊 Excel 风格界面 - 熟悉的外观和操作
- 🌐 无需浏览器 - 直接在桌面使用
- 📐 响应式设计 - 适配不同屏幕尺寸
- 🎨 可自定义界面 - 支持修改样式和功能

## 系统要求

- Python 3.8 或更高版本
- macOS 或 Windows
- 至少 100MB 可用磁盘空间

## 技术架构

- **后端**：Python + webview
- **前端**：HTML5 + CSS3 + JavaScript
- **界面**：Excel 风格设计

## 文件结构

```
EXCEL五子棋/
├── app.py                      # 主程序
├── index.html                  # 网页界面
├── style.css                   # 样式文件
├── script.js                   # JavaScript功能
├── requirements.txt            # 依赖包列表
├── 启动Excel应用.command        # Mac 启动脚本
├── 启动Excel应用.bat           # Windows 启动脚本
├── 快速启动.txt                # 快速启动指南
├── 使用说明.txt                # 详细使用说明
└── README.md                   # 本文件
```

## 详细说明

详细使用说明请查看 `使用说明.txt` 文件。

## 自定义

您可以：
- 修改 `style.css` 更改界面样式
- 编辑 `script.js` 添加新功能
- 调整 `app.py` 中的窗口大小和标题

## 许可证

本项目遵循原始项目的许可证。

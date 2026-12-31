# 只因幸存者

使用 Godot 4.8 开发的中文俯视角生存游戏。选择角色，在 25 关中躲开敌群、收集玉米、升级武器，搭配羁绊并解锁进化。

## 下载与运行

Windows x64 用户可在 Releases 下载 v1.8.3 单文件 EXE，无需安装 Godot。源码运行请用 Godot 4.8 标准版导入 project.godot，按 F5 开始。

## v1.8.3

- 为 60 把武器与 102 件饰品增加机制标签，保留五类羁绊。
- 商店可预览单件属性、材料状态与进化效果。
- 闪避率可通过升级、3 把武器及 4 件饰品提升，最高 40%。

[装备分类](docs/v1.8.3-gear.md) · [更新与测试记录](docs/v1.8.3.md)

![商店与武器详情](docs/v183-weapon.png)

## 测试与导出

在工程根目录运行下列命令。Windows 导出需要安装与编辑器版本匹配的官方导出模板。公开源码使用标准模板，发行包使用带游戏图标的模板。

~~~sh
godot --headless --import
godot --headless --script tests/suite.gd -- --full
godot --headless --export-release "Windows Desktop" "build/只因幸存者-v1.8.3.exe"
~~~

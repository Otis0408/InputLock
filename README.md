# InputLock 输入法锁定

A lightweight macOS menu bar app that locks your input method and prevents unwanted switching.

一款轻量级 macOS 菜单栏应用，锁定当前输入法，防止误切换。

## Problem / 解决的问题

On macOS, input methods can be switched accidentally via keyboard shortcuts or by certain apps. This is especially frustrating for users who primarily use one input method (e.g., Chinese Pinyin) and don't want it to randomly switch to ABC or another layout during typing.

在 macOS 上，输入法经常因快捷键误触或应用切换而被意外改变。对于主要使用某一种输入法（如中文拼音）的用户来说，打字时突然跳到英文键盘非常烦人。InputLock 解决了这个问题——锁定后，任何切换操作都会被立即回弹。

## Features / 功能

- **One-click lock** — Lock the current input method with a single click / 一键锁定当前输入法
- **Auto-revert** — Any input source change is reverted within ~50ms / 自动回弹，切换后约 50ms 内恢复
- **Menu bar only** — No Dock icon, lives quietly in the status bar / 仅菜单栏显示，不占 Dock 位置
- **Pick any input method** — Choose which input method to lock from the dropdown list / 可从列表中选择要锁定的输入法

## Architecture / 架构

```
Sources/InputLock/
├── main.swift                 # App entry point, sets .accessory activation policy
├── AppDelegate.swift          # Wires components together
├── InputSourceManager.swift   # Carbon TIS API wrapper (list, get, select input sources)
├── LockController.swift       # Lock/unlock logic + input source change monitoring
└── StatusBarController.swift  # NSStatusItem menu bar UI
```

### How it works / 工作原理

1. **InputSourceManager** wraps the Carbon `TIS*` APIs (`TISCopyCurrentKeyboardInputSource`, `TISSelectInputSource`, `TISCreateInputSourceList`) in a Swift-friendly interface.

2. **LockController** listens for the `kTISNotifySelectedKeyboardInputSourceChanged` distributed notification. When locked, if the input source changes to anything other than the locked target, it immediately calls `TISSelectInputSource` to switch back. A re-entrancy guard (`isReverting`) prevents infinite loops.

3. **StatusBarController** builds an `NSMenu` attached to an `NSStatusItem`, showing lock status, available input methods, and toggle controls. The menu is rebuilt each time it opens via `NSMenuDelegate`.

## Tech Stack / 技术栈

| Component | Technology |
|-----------|-----------|
| Language | Swift 5.9+ |
| UI Framework | AppKit (NSStatusItem + NSMenu) |
| Input Method Control | Carbon Framework (TIS API) |
| Event Monitoring | DistributedNotificationCenter |
| Build System | Swift Package Manager |
| Platform | macOS 13+ (Ventura and later) |

## Install / 安装

### Download / 下载

Download the latest `InputLock.app.zip` from [Releases](https://github.com/Otis0408/InputLock/releases), unzip, and drag to `/Applications`.

从 [Releases](https://github.com/Otis0408/InputLock/releases) 下载最新的 `InputLock.app.zip`，解压后拖入 `/Applications` 即可。

### Build from source / 从源码编译

```bash
git clone https://github.com/Otis0408/InputLock.git
cd InputLock
swift build -c release
```

Then create an `.app` bundle or run directly:

```bash
.build/release/InputLock
```

## Usage / 使用方法

1. Launch the app — a keyboard icon appears in the menu bar / 启动后菜单栏出现键盘图标
2. Click the icon → **锁定当前输入法** to lock / 点击图标 → 锁定当前输入法
3. Click again → **解锁输入法** to unlock / 再次点击 → 解锁输入法
4. Or select a specific input method from the list to lock to it / 也可从列表中选择要锁定的输入法

## License / 许可

MIT

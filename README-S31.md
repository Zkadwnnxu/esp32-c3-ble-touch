## ESP32-S31-Function-CoreBoard-1（16 MB）

S31 固件使用 Arduino-ESP32 4.0.0。电脑通过板上的 USB-UART 口发送命令，手机通过蓝牙接收触摸。上游网页的在线烧录按钮会安装 C3 固件；S31 使用本地烧录包。

### 从现成固件重刷

打开 release-assets/s31-touch-uart 目录，在 PowerShell 中运行下面的命令。请按设备管理器显示的端口替换 COM3。脚本依赖支持 S31 的 esptool，已用 5.3.1 验证。可通过 -Esptool 指定可执行文件路径。烧录会覆盖当前引导程序、分区表和应用。

```powershell
.\flash-s31.ps1 -Port COM3
```

### 编译

安装 Arduino CLI 和乐鑫板卡包后，在仓库根目录运行：

```powershell
arduino-cli core install esp32:esp32@4.0.0 --additional-urls https://espressif.github.io/arduino-esp32/package_esp32_index.json
.\scripts\build-s31.ps1
```

脚本为 16 MB 板生成固件到 build-s31 目录，采用 Arduino 的 default_8MB 分区方案。串口使用 UART0，115200 波特率。

### 安卓测试

1. 保持板子连在电脑 USB-UART 口。在安卓系统蓝牙设置中配对 S31-Touch-xxxx。
2. 在电脑 Chrome 或 Edge 打开[串口控制台](https://AntonVanke.github.io/esp32-c3-ble-touch/)，只点连接串口，选板子的 COM 口。网页中有关 C3 名称的提示适用于原版，实际蓝牙名以串口状态为准。
3. 安卓浏览器打开[触摸测试页](https://AntonVanke.github.io/esp32-c3-ble-touch/target.html)。串口状态 ready 为 true 后，从电脑触发中心点击和向上滑动。
4. 手机端应显示 touch，中心点击应落在屏幕中间。上滑应留下从靠下位置到靠上位置的轨迹。这个页面验证浏览器收到的输入类型和坐标。

也可以从串口终端发送以下 ASCII 命令，每条以换行结束。测试时只打开一个串口程序。

```text
status
tap 500 500
swipe 500 800 500 200 650
```

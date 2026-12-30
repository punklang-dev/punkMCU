# punkMCU v1.0

Fast, zero-bloat microcontroller development suite written in **pure `punk`**.
Edit, check, build, flash, run in IRAM, and monitor **ESP32 (C3 / C6 / H2 / Classic / S2 / S3)**, **Arduino (Uno / Nano / Mega)**, and **Raspberry Pi Pico** without Java, Electron, Python GUIs, or multi-GB toolchains.

## Architecture (Native vs Bridge)

| Board ID | Target | Backend | Notes |
| --- | --- | --- | --- |
| `esp32c3` | ESP32-C3 (RISC-V RV32IM) | **Native `punk`** | `0 C`, `0 ESP-IDF`, `0 libc` — hardware verified on rev v0.4 |
| `esp32c6` | ESP32-C6 (RISC-V RV32IM) | **Native `punk`** | `0 C`, `0 ESP-IDF`, `0 libc` (`esptool >= 4.6` to flash) |
| `esp32h2` | ESP32-H2 (RISC-V RV32IM) | **Native `punk`** | `0 C`, `0 ESP-IDF`, `0 libc` (`esptool >= 4.6` to flash) |
| `rv32` | Generic RV32IM flat binary | **Native `punk`** | Pure RV32IM machine code image |
| `esp32` | ESP32 Classic (Xtensa) | `arduino-cli` bridge | Compiles & uploads `.ino` via `esp32:esp32:esp32` |
| `esp32s3` | ESP32-S3 (Xtensa) | `arduino-cli` bridge | Compiles & uploads `.ino` via `esp32:esp32:esp32s3` |
| `esp32s2` | ESP32-S2 (Xtensa) | `arduino-cli` bridge | Compiles & uploads `.ino` via `esp32:esp32:esp32s2` |
| `uno` | Arduino Uno R3 (ATmega328P) | `arduino-cli` bridge | Compiles & uploads `.ino` via `arduino:avr:uno` |
| `nano` | Arduino Nano (ATmega328P) | `arduino-cli` bridge | Compiles & uploads `.ino` via `arduino:avr:nano` |
| `mega` | Arduino Mega 2560 | `arduino-cli` bridge | Compiles & uploads `.ino` via `arduino:avr:mega` |
| `pico` | Raspberry Pi Pico (RP2040) | `arduino-cli` bridge | Compiles & uploads `.ino` via `rp2040:rp2040:rpipico` |

## punkMCU Studio 1.0 (Native X11 IDE)

- **73 KB static binary** (`ldd punkmcu_studio` → `not a dynamic executable`)
- **0 Java · 0 Electron · 0 Python · 0 GTK · 0 libc**
- Syntax-highlighted `.pnk` / `.ino` editor with mouse wheel & keyboard scrolling
- Live `/dev/ttyACM*` & `/dev/ttyUSB*` detection via raw Linux `SYS_getdents64`
- One-click **CHECK / BUILD / FLASH / RUN RAM / MONITOR** streaming via raw Linux pipes
- `0.0%` idle CPU via `SYS_poll`

```bash
./run_studio.sh
```

## CLI Usage (`./punkmcu`)

```bash
./punkmcu boards                                   # List all targets
./punkmcu detect                                   # Detect connected USB-Serial board
./punkmcu check examples/esp32c3_bench.pnk esp32c3 # Compile-check (~5 ms)
./punkmcu build esp32c3 examples/esp32c3_bench.pnk # Emit validated ESP32-C3 image (~3 ms)
./punkmcu run-ram esp32c3 examples/esp32c3_blink.pnk /dev/ttyACM0 # Zero-wear IRAM run
./punkmcu flash esp32c3 examples/esp32c3_blink.pnk /dev/ttyACM0   # Flash & verify at 0x0
./punkmcu monitor /dev/ttyACM0 5                   # Live 115200-baud USB-Serial monitor
```

## Verified Live on Real `ESP32-C3 (revision v0.4)`

Compiled directly with `punk` RV32IM (`selfhost/ir_rv32.pnk`), zero C, zero ESP-IDF, zero libc:

- **`examples/esp32c3_blink.pnk`** — `880 bytes`, compiled in `2–3 ms`, checksum `b4` valid, flashed to `0x0` in `0.0 s`:
  ```text
  [punkMCU] blink #2
  [punkMCU] blink #3
  [punkMCU] blink #4
  ```
- **`examples/esp32c3_button.pnk`** — `1,152 bytes`, compiled in `3 ms`, checksum `cf` valid (reads physical `BOOT` button on `GPIO9` via `mmio_read(0x6000403C)`).
- **`examples/esp32c3_bench.pnk`** — `1,456 bytes`, compiled in `3 ms`, checksum `1f` valid, bit-exact on silicon:
  ```text
  [run #1] fib(24)=46368  hash(100k)=1757220999
  [run #2] fib(24)=46368  hash(100k)=1757220999
  [run #3] fib(24)=46368  hash(100k)=1757220999
  ```

## ESP32-C3 Technical Highlights

- Safe memory layout: IRAM entry at `0x40380000`, DRAM `.rodata` at `0x3FC90000` (+64 KB offset avoids C3 physical SRAM aliasing), stack at `0x3FCDF000`.
- Auto-disables all 3 watchdogs (`RTC_WDT`, `SWD`, `TIMG0_WDT`) in the bare-metal prologue.
- Lossless USB-Serial-JTAG intrinsics (`usb_putc`, `usb_puts`, `usb_print_i64`, `usb_flush`) with bounded `EP1_CONF & 2` (`TX_FREE`) FIFO polling.
- Note: if you plug an ESP32-C3 while holding `BOOT`, it enters download mode until `RST` is tapped (or replugged without `BOOT`). `run-ram` works directly even in download mode.

## Requirements

- `punk` compiler (from [punklang-dev/punk](https://github.com/punklang-dev/punk))
- `esptool.py` (for flashing/IRAM boot on ESP32 targets)
- `arduino-cli` (only required for `[BRIDGE]` boards: AVR, Xtensa ESP32/S2/S3, RP2040)
- `pyserial` (optional, used by `./punkmcu monitor`)

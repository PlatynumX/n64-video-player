# N64Video r1 — SummerCart64 streaming test

First hardware-oriented build for streaming the converted **Night of the Lizard** episode from a SummerCart64 SD card using libdragon preview's H.264 FMV decoder.

## Hardware target

- Nintendo 64
- Expansion Pak required (8 MiB RDRAM)
- SummerCart64 / SC64
- FAT16/FAT32/exFAT SD card supported by libdragon

## SD card layout

Copy the two separately supplied media files to:

```text
/videos/night_of_the_lizard.h264
/videos/night_of_the_lizard.wav64
```

Do **not** put the episode inside the ROM. The player streams it from SD.

## Controls

- **D-left:** seek back 10 seconds
- **D-right:** seek forward 10 seconds
- **Start or B:** stop playback (reset the N64 to relaunch r1)

Pause is deliberately disabled in r1. The current libdragon preview `fmv` pause control halts video advancement without pausing the audio mixer, which would desynchronize playback. Seeking does resynchronize the audio track.

## Converted media profile

Video:
- H.264 elementary stream
- 320x240
- square pixels / true 4:3
- 20.00 fps as interpreted by libdragon (`time_scale=40`, `num_units_in_tick=1`)
- constrained baseline, yuv420p
- BT.709 full-range
- four slices, no B-frames, one reference frame, deblocking disabled

Audio:
- libdragon WAV64 v6
- uncompressed signed PCM16 big-endian
- mono
- 32,000 Hz

The pair is about 112 MB and is streamed on demand; it is not loaded into RDRAM as a whole.

## Building

This project intentionally tracks libdragon's `preview` branch because the H.264 codec is currently there.

The included GitHub Actions workflow installs the current MIPS64 toolchain, builds libdragon `preview`, builds `n64video-r1.z64`, and uploads both the ROM and a small build report.

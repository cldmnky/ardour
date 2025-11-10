# Building Ardour for Raspberry Pi 5

This directory contains scripts and configurations for building Ardour on/for Raspberry Pi 5.

## Overview

Raspberry Pi 5 uses an ARM Cortex-A76 CPU with the `aarch64` (64-bit ARM) architecture. Ardour already has support for ARM/NEON optimizations, which will be automatically enabled for the RPi5 build.

## Build Options

You have two options for building:

### Option 1: Cross-Compilation (Recommended for Development)

Cross-compile on your Mac/Linux workstation using Docker/Podman. This is faster than building on the Pi itself.

**Requirements:**
- Docker or Podman installed on your workstation
- 10+ GB free disk space

**Steps:**

1. Run the build script:
   ```bash
   ./build-rpi5.sh
   ```

2. This will:
   - Build a Docker container with the aarch64 cross-compilation toolchain
   - Compile Ardour for Raspberry Pi 5
   - Output the build to `build-rpi5/install/`

3. Copy to your Raspberry Pi:
   ```bash
   rsync -avz build-rpi5/install/ pi@raspberrypi.local:/opt/ardour/
   ```

4. On the Raspberry Pi, install runtime dependencies:
   ```bash
   sudo apt-get update
   sudo apt-get install libasound2 libcurl4 libarchive13 liblo7 \
     libtag1v5 librubberband2 libfftw3-3 libaubio5 libxml2 \
     libsamplerate0 libsndfile1 libjack-jackd2-0 libpulse0 \
     libgtkmm-2.4-1v5 libglibmm-2.4-1v5 libpangomm-1.4-1v5
   ```

### Option 2: Native Compilation on Raspberry Pi

Build directly on the Raspberry Pi. This is simpler but much slower (30-60+ minutes).

**Requirements:**
- Raspberry Pi 5 with Raspberry Pi OS (64-bit)
- 4+ GB free disk space
- Internet connection

**Steps:**

1. Copy this repository to your Raspberry Pi

2. Run the native build script:
   ```bash
   ./build-rpi5-native.sh
   ```

3. The script will:
   - Install all necessary build dependencies
   - Configure the build for aarch64 with NEON optimizations
   - Build Ardour using all available CPU cores
   - Optionally install to `/usr/local`

## Build Configuration

Both build methods use the following configuration:

- **Target:** `aarch64` (64-bit ARM)
- **Optimizations:** Enabled, including ARM NEON intrinsics
- **Audio Backends:** ALSA, PulseAudio, JACK
- **C++ Standard:** C++17
- **Installation Prefix:** `/usr/local` (native) or `/opt/ardour` (cross-compile)

## Performance Notes

The Raspberry Pi 5 has:
- Quad-core ARM Cortex-A76 @ 2.4 GHz
- NEON SIMD support (automatically detected and used)
- 4GB or 8GB RAM (8GB recommended for larger projects)

Ardour's ARM NEON optimizations will provide significant performance improvements for audio processing on the Pi 5 compared to generic ARM builds.

## Troubleshooting

### Cross-Compilation Issues

If the Docker build fails, you can manually enter the container for debugging:
```bash
podman run -it --rm -v $(pwd):/ardour:Z ardour-rpi5-builder bash
```

### Native Build Issues

If you run out of memory during native compilation:
1. Reduce parallel jobs: Edit `build-rpi5-native.sh` and change `-j$BUILD_JOBS` to `-j2` or `-j1`
2. Add swap space if needed:
   ```bash
   sudo dphys-swapfile swapoff
   sudo nano /etc/dphys-swapfile  # Increase CONF_SWAPSIZE to 2048
   sudo dphys-swapfile setup
   sudo dphys-swapfile swapon
   ```

### Runtime Issues

If Ardour crashes or performs poorly:
- Ensure you're running the 64-bit version of Raspberry Pi OS
- Check CPU governor: `cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor` (should be "performance" for audio work)
- Set performance mode: `sudo cpupower frequency-set -g performance`

## MIDI Clock Sync Fix

This branch includes a comprehensive fix for MIDI clock sync issues during loop playback (see commit ce0722ec8a). When building for the RPi5, this fix will be included automatically.

## Additional Resources

- [Ardour Manual](https://manual.ardour.org/)
- [Raspberry Pi 5 Documentation](https://www.raspberrypi.com/documentation/computers/raspberry-pi-5.html)
- [Audio Configuration on Linux](https://manual.ardour.org/setting-up-your-system/platform-specifics/linux/)

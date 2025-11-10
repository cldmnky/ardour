#!/bin/bash
# Native build script for Raspberry Pi 5 (run this ON the Pi)

set -e

echo "=== Building Ardour natively on Raspberry Pi 5 ==="
echo ""
echo "This will install dependencies and build Ardour."
echo "This may take several hours on a Raspberry Pi 5."
echo ""
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 0
fi

# Install build dependencies
echo ""
echo "Installing build dependencies..."
sudo apt-get update
sudo apt-get install -y \
    build-essential \
    python3 \
    python3-dev \
    git \
    pkg-config \
    make \
    automake \
    autoconf \
    libtool \
    intltool \
    gettext \
    libasound2-dev \
    libcurl4-gnutls-dev \
    libarchive-dev \
    liblo-dev \
    libtag1-dev \
    vamp-plugin-sdk \
    librubberband-dev \
    libfftw3-dev \
    libaubio-dev \
    libxml2-dev \
    libboost-dev \
    liblrdf0-dev \
    libsamplerate0-dev \
    libsndfile1-dev \
    libsigc++-2.0-dev \
    libglibmm-2.4-dev \
    libpangomm-1.4-dev \
    libgtkmm-2.4-dev \
    libgtk2.0-dev \
    libsuil-dev \
    liblilv-dev \
    libsratom-dev \
    libsord-dev \
    libserd-dev \
    lv2-dev \
    libjack-jackd2-dev \
    libpulse-dev

# Configure build
echo ""
echo "Configuring build for Raspberry Pi 5 (aarch64)..."
python3 waf configure \
    --dist-target=aarch64 \
    --no-phone-home \
    --optimize \
    --prefix=/usr/local \
    --freedesktop \
    --with-backends=alsa,pulseaudio,jack \
    --cxx11

# Build (use all cores minus one to keep system responsive)
CORES=$(nproc)
BUILD_JOBS=$((CORES > 1 ? CORES - 1 : 1))

echo ""
echo "Building Ardour using $BUILD_JOBS parallel jobs..."
echo "This will take a while (30-60+ minutes on RPi5)..."
python3 waf build -j$BUILD_JOBS

# Install
echo ""
echo "Build complete!"
echo ""
read -p "Install to /usr/local? (requires sudo) (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    sudo python3 waf install
    echo ""
    echo "=== Installation Complete ==="
    echo "You can now run Ardour from the application menu or by typing 'ardour8' in a terminal"
else
    echo ""
    echo "To install later, run: sudo python3 waf install"
fi

echo ""
echo "=== Build Complete ==="

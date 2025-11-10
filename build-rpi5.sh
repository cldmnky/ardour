#!/bin/bash
# Build script for Raspberry Pi 5 using Podman/Docker

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="ardour-rpi5-builder"
CONTAINER_NAME="ardour-rpi5-build"

echo "=== Building Ardour for Raspberry Pi 5 ==="
echo ""

# Check if podman or docker is available
if command -v podman &> /dev/null; then
    CONTAINER_CMD="podman"
    echo "Using Podman"
elif command -v docker &> /dev/null; then
    CONTAINER_CMD="docker"
    echo "Using Docker"
else
    echo "Error: Neither podman nor docker found. Please install one of them."
    exit 1
fi

# Build the container image
echo ""
echo "Building container image..."
$CONTAINER_CMD build -t $IMAGE_NAME -f Dockerfile.rpi5 .

# Create output directory
mkdir -p "${SCRIPT_DIR}/build-rpi5"

# Run the build
echo ""
echo "Running build in container..."
$CONTAINER_CMD run --rm \
    --name $CONTAINER_NAME \
    -v "${SCRIPT_DIR}:/ardour:Z" \
    -v "${SCRIPT_DIR}/build-rpi5:/ardour/build:Z" \
    $IMAGE_NAME

echo ""
echo "=== Build Complete ==="
echo "Output is in: ${SCRIPT_DIR}/build-rpi5/install"
echo ""
echo "To copy to your Raspberry Pi:"
echo "  rsync -avz build-rpi5/install/ pi@raspberrypi:/opt/ardour/"
echo ""
echo "On the Pi, you may need to install runtime dependencies:"
echo "  sudo apt-get install libasound2 libcurl4 libarchive13 liblo7 libtag1v5 \\"
echo "    librubberband2 libfftw3-3 libaubio5 libxml2 libsamplerate0 libsndfile1 \\"
echo "    libjack-jackd2-0 libpulse0 libgtkmm-2.4-1v5"

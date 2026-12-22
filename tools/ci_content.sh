#!/bin/sh
# What the content tools need on GitHub. The Ubuntu server for ffmpeg can take a quarter of an hour; this takes seconds.
set -e
pip install -q -r "$(dirname "$0")/../content/tools/requirements.txt" imageio-ffmpeg==0.6.0
sudo ln -sf "$(python3 -c 'import imageio_ffmpeg; print(imageio_ffmpeg.get_ffmpeg_exe())')" /usr/local/bin/ffmpeg
ffmpeg -version | head -1

#!/bin/sh
# Run one audio_downloader command, then push published files to the station
# Dropbox. rclone copy overwrites by exact name and never deletes anything, so
# it is safe to run alongside the station PC. The upload runs even if the
# command partially failed, so good carts still ship. The command's own exit
# code is preserved for systemd and for the email alerts.
set -u

/opt/audio-downloader/venv/bin/python -m audio_downloader "$@"
rc=$?

OUT="${AUDIO_OUTPUT_ROOT:-/var/lib/audio-downloader/dropbox}"
CONF="/var/lib/audio-downloader/rclone.conf"
if [ -f "$CONF" ] && [ -d "$OUT" ]; then
    /usr/bin/rclone --config "$CONF" copy "$OUT" dropbox: --update --exclude "*.new" \
        --checksum --transfers 2 --low-level-retries 10 --log-level INFO \
        || echo "audio-downloader: rclone upload to Dropbox failed" >&2
fi

exit "$rc"

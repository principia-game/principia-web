#!/bin/bash -eu

LEVEL=$1

DATADIR=/srv/principia-web/data

podman cp ${DATADIR}/levels/${LEVEL}.plvl ss:/tmp/principia_cache/lvl/db/${LEVEL}.plvl

podman exec ss /principia/principia principia://play/lvl/db/${LEVEL}

OUTPUT=0

while [ "$OUTPUT" -eq 0 ]; do
    OUTPUT=$(podman exec ss sh -c "[ -e '/principia/ss-0.png' ] && echo 1 || echo 0")

    echo "File existence check result: $OUTPUT"

    sleep 0.1
done

sleep 1

SCREENSHOT=${DATADIR}/thumbs_src/${LEVEL}.png

podman cp ss:/principia/ss-0.png ${SCREENSHOT}
sleep 0.35
podman exec ss rm /principia/ss-0.png

magick ${SCREENSHOT} -quality 85 ${DATADIR}/thumbs/${LEVEL}.jpg
magick ${SCREENSHOT} -resize 240 -unsharp 0x0.55+0.55+0.008 -quality 92 ${DATADIR}/thumbs_low/${LEVEL}.jpg

chmod 666 ${DATADIR}/thumbs/${LEVEL}.jpg
chmod 666 ${DATADIR}/thumbs_low/${LEVEL}.jpg

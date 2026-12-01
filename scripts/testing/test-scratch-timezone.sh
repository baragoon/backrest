#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
  echo "Usage: sh $0 <scratch-image>" >&2
  exit 2
fi

image=$1
arch=$(docker image inspect --format '{{.Architecture}}' "$image")
tmpdir=$(mktemp -d)
trap 'rm -f "$tmpdir/schedule.test"; rmdir "$tmpdir"' EXIT

CGO_ENABLED=0 GOOS=linux GOARCH="$arch" go test -c -o "$tmpdir/schedule.test" ./internal/protoutil
docker run --rm --entrypoint /schedule.test \
  -e TZ=Europe/Helsinki -e BACKREST_TEST_IMAGE_TIMEZONE=1 \
  -v "$tmpdir/schedule.test:/schedule.test:ro" \
  "$image" -test.v -test.run '^TestResolveScheduleImageTimezone$'

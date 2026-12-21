#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Music and sounds for the boot splash. The splash runs long before there is
# any audio, so its logo waits for this script to start the music. It plays
# until EmulationStation is up.

RUN=/run/rocknix-splash
SHARE=/usr/share/rocknix-splash
FUNCTIONS=/etc/profile.d/001-functions

[ -s ${RUN}/sound ] || exit 0
SOUNDS=${SHARE}/$(cat ${RUN}/sound)
[ -d "${SOUNDS}" ] || exit 0
. ${FUNCTIONS}
export LC_ALL=C

menu_up() { pidof emulationstation >/dev/null; }

# A real sink, not the placeholder PipeWire offers without a sound card
i=0
until pactl list short sinks 2>/dev/null | grep -v auto_null | grep -q .; do
  i=$((i + 1))
  [ ${i} -gt 300 ] && exit 0
  sleep 0.1
done
menu_up && exit 0

# autostart sets this too, but maybe only after the first note
VOLUME=$(get_setting audio.volume)
pactl set-sink-volume @DEFAULT_SINK@ "${VOLUME:-60}%" 2>/dev/null

play() { exec paplay --latency-msec=50 "${SOUNDS}/${1}.ogg" 2>/dev/null; }

# logo: the notes for the logo animation, running on into the tune
# music: the tune alone, for repeats and when the logo could not wait
TRACK=logo
if [ -e ${RUN}/late ] || [ -e ${RUN}/stop ]; then TRACK=music; fi
(
  trap 'kill ${P} 2>/dev/null; exit' TERM
  while :; do
    play ${TRACK} &
    P=$!
    echo ${P} > ${RUN}/music
    wait ${P} || exit
    TRACK=music
  done
) &
MUSIC=$!
sleep 0.1
touch ${RUN}/cue

# One line for every hop. Ends by itself when the splash does.
# Hops from before the music are old news and are skipped.
if [ -p ${RUN}/hops ]; then
  {
    while read -r -t 0.02 n; do :; done
    while read -r n; do
      play hop${n} &
    done
  } < ${RUN}/hops &
fi

# Also covers the black moment between the splash and the menu
i=0
until menu_up || [ ${i} -gt 900 ]; do
  i=$((i + 1))
  sleep 0.1
done
[ ${i} -gt 900 ] || sleep 0.8

play ready &
READY=$!
ID=$(pactl list sink-inputs 2>/dev/null | awk -v p="\"$(cat ${RUN}/music)\"" \
  '/^Sink Input #/ { id = substr($3, 2) } /application.process.id/ && $3 == p { print id; exit }')
if [ -n "${ID}" ]; then
  for v in 82 66 52 39 27 16 7; do
    pactl set-sink-input-volume ${ID} ${v}% 2>/dev/null
    sleep 0.09
  done
fi
kill ${MUSIC} 2>/dev/null
wait ${READY}
exit 0

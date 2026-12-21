#!/bin/sh
# SPDX-License-Identifier: GPL-2.0
# Runs right before KWin starts: asks the boot splash to let go of the display
# and waits until it has (a logo that has begun may finish). Remembers how long the boot took for next time.

RUN=/run/rocknix-splash
TIME=/storage/.cache/rocknix-splash.time

# No splash, or KWin is only being restarted
[ -e ${RUN}/on ] && [ ! -e ${RUN}/stop ] || exit 0
touch ${RUN}/stop

i=0
while [ ! -e ${RUN}/free ] && [ ${i} -lt 80 ]; do
  sleep 0.05
  i=$((i + 1))
done

if [ -s ${RUN}/free ]; then
  mkdir -p ${TIME%/*}
  cp ${RUN}/free ${TIME}
fi
exit 0

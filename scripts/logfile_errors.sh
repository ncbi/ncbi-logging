#!/usr/bin/bash

#export PATH="$HOME/bin:$HOME/.local/bin:/opt/python-all/bin:$HOME/google-cloud-sdk/bin:/netopt/ncbi_tools64/bin/:$PATH"

#umask u=rwx,g=,o=

set -u

date

cd /home/vartanianmh/logs || exit

DATE=$(date "+%Y%m%d") #_%H%M%S
YESTERDAY_DASH=$(date -d "yesterday" "+%Y-%m-%d")
YESTERDAY=${YESTERDAY_DASH//-/}

OUTFILE="$HOME/logs/logfile_errors.$DATE.out"
grep -h -i -e Error -e mbiguo -e errno -e "Bad file descriptor" ./*"$YESTERDAY".log \
    | grep -v "event" \
    | grep -v "matched no objects" \
    | cut -d' ' -f4- | sort | uniq -c | sort -rn \
    &> "$OUTFILE"

if [ -s "$OUTFILE" ]; then
        mailx -s "Strides Analytics: logfile errors" vartanianmh@ncbi.nlm.nih.gov < "$OUTFILE"
fi

exit 0

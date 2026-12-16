#!/bin/bash

acct_logmon

mkdir -p "$VASTFS"/s3_prod/objects
cd "$VASTFS/s3_prod/objects" || exit
gcloud storage cp -n ./*.gz gs://logmon_objects/s3/
find "$VASTFS/s3_prod/objects" -mtime +10 -delete

#mkdir -p "$VASTFS"/gs_prod/objects
#cd "$VASTFS/gs_prod/objects" || exit
#gcloud storage cp -n ./*.gz gs://logmon_objects/gs/
#find "$VASTFS/gs_prod/objects" -mtime +10 -delete

echo "Done"

exit 0

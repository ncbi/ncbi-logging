#!/usr/bin/bash

set -o nounset # same as -u
set -o errexit # same as -e
set -o pipefail
shopt -s nullglob globstar

export SCRIPTDIR="$PWD"
export PREFIX="strides_analytics"
export PGVER="postgresql-12.3"
export PGDATA="$HOME/pgdata12"
export PATH="$HOME/bin:$HOME/.local/bin:/opt/python-all/bin:$HOME/google-cloud-sdk/bin:/netopt/ncbi_tools64/bin/:$PATH"
export PATH="$PATH:$HOME/ncbi-logging/parser/bin:$HOME/ncbi-logging/parser/bin:$HOME/bin"
export AWS_PROFILE="strides-analytics"
export LD_LIBRARY_PATH="$HOME/$PGVER/lib"
export LD_LIBRARY_PATH="$HOME/lib:$HOME/.local/lib:$LD_LIBRARY_PATH"
export LOGDIR=$HOME
export PYTHONWARNINGS="ignore::DeprecationWarning" # bq still uses deprecated imp
export VASTFS="/netmnt/vast01/sra/strides_analytics"
DATE=$(date "+%Y%m%d") #_%H%M%S
export DATE
export "RAMDISK=/dev/shm"
YESTERDAY_DASH=$(date -d "yesterday" "+%Y-%m-%d")
export YESTERDAY_DASH
YESTERDAY=${YESTERDAY_DASH//-/}
export YESTERDAY
YESTERDAY_UNDER=$(date -d "yesterday" "+%Y_%m_%d")
export YESTERDAY_UNDER
TODAY=$(date "+%Y%m%d")
export TODAY

HOST=$(hostname)
export HOST

function acct_logmon {
    echo "Setting gcloud to logmon"
    export CLOUDSDK_CONFIG=$HOME/gcp-logmon/
    export CLOUDSDK_CORE_PROJECT="ncbi-logmon"
#    gcloud config set account 253716305623-compute@developer.gserviceaccount.com
    sleep ".$RANDOM"
    gcloud config set storage/process_count 1
    gcloud config set storage/thread_count 1
}

function acct_datastore_protected {
    echo "Setting gcloud to datastore protected"
    export CLOUDSDK_CONFIG=$HOME/gcp-datastore-protected/
    export CLOUDSDK_CORE_PROJECT="nih-sra-datastore-protected"
    sleep ".$RANDOM"
    gcloud config set storage/process_count 1
    gcloud config set storage/thread_count 1
}

function acct_datastore {
    echo "Setting gcloud to datastore"
    export CLOUDSDK_CONFIG=$HOME/gcp-datastore/
    export CLOUDSDK_CORE_PROJECT="nih-sra-datastore"
    sleep ".$RANDOM"
    gcloud config set storage/process_count 1
    gcloud config set storage/thread_count 1
}


indent() { sed 's/^/  /'; }

# lmem14 too busy to share
#renice +19 -p $$ &> /dev/null

SQLCACHE="$RAMDISK/${USER}_${DATE}"
#SQLCACHE="$RAMDISK/${USER}"
mkdir -p "$SQLCACHE"
if [ ! -s "$SQLCACHE/buckets.db" ]; then
    acct_logmon
#    export CLOUDSDK_CORE_PROJECT="ncbi-logmon"
    echo "Refreshing sqlite cache $SQLCACHE"
#    gcloud config set account 253716305623-compute@developer.gserviceaccount.com

    gcloud --no-user-output-enabled storage cp gs://logmon_cfg/buckets.db "$SQLCACHE/buckets.db"
fi

# Usage: results=$(sqlcmd "select foo from bar")
sqlcmd() {
    local query="$1"
    sqlite3 -batch "${SQLCACHE}/buckets.db" << EOF
.headers off
.mode tabs
.nullvalue NULL
${query} ;
EOF
}

export STRIDES_SCOPE="public"

case "$HOSTNAME" in
    iebdev12)
        export STRIDES_SCOPE="public"
        export TMP="/tmp/$USER"
        ;;
    intprod11)
        export STRIDES_SCOPE="private"
        export TMP="/export/home/TMP/$USER"
        export RAMDISK="$HOME/ramdisk"
        ;;
    lmem14)
        export STRIDES_SCOPE="public"
        export TMP="/tmp/$USER"
        ;;
    *) ;;

esac

if [ "$STRIDES_SCOPE" == "private" ]; then
    export DATASET="strides_analytics_private"
    export MIRROR_BUCKET="gs://logmon_logs_private"
    export PARSE_BUCKET="gs://logmon_logs_parsed_private"
    export PARSE_VER="/v3"
else
    acct_logmon
    # export CLOUDSDK_CORE_PROJECT="ncbi-logmon"
    export DATASET="strides_analytics"
    export MIRROR_BUCKET="gs://logmon_logs"
    export PARSE_BUCKET="gs://logmon_logs_parsed_us"
    export PARSE_VER=""
fi

echo "____________________________"
date

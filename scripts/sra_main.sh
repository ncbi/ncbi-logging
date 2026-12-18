#!/bin/bash

# shellcheck source=strides_env.sh
. ./strides_env.sh

export PATH="$PATH":/opt/sybase/utils/bin
mkdir -p "$VASTFS/sra_main"

cd "$VASTFS/sra_main" || exit

echo -e "SELECT [service_name] + '://' + bucket as full_bucket, [service_name] ,[bucket] ,[geo_region] ,[storage_class] ,[status] ,[created] ,[root_url] ,[sra_owned] ,[file_cnt] ,[protected] ,[open_data] ,[restricted] ,[mirrors] FROM [SRA_Main].[dbo].[SRAFilesDomain] (nolock) where service_name in ('s3','gs','sra-sos') and bucket like 'sra-%' order by status desc, storage_class desc, service_name, bucket;\ngo\n" | \
    sqsh-ms-lb -m csv -h -S SRA_BATCH -U anyone -a 1 \
    > "sra_buckets.$DATE.csv"

set +e
    wc -l sra_buckets."$DATE".csv

    cut -d, -f 1 sra_buckets."$DATE".csv  > bucket_today
    cut -d, -f 1 sra_buckets."$YESTERDAY".csv > bucket_yesterday

    if ! diff bucket_today bucket_yesterday; then
        diff bucket_today bucket_yesterday | mailx -s "Strides Analytics: Bucket Difference" vartanianmh@ncbi.nlm.nih.gov
    fi

    rm -f bucket_today bucket_yesterday
set -e

echo -e "select * from [SRA_Main].[dbo].[SRAFiles] (nolock) order by acc,file_id;\ngo\n" |
    sqsh-ms-lb -m csv -h -S SRA_BATCH -U anyone -a 1 > "sramain.$DATE.csv"

echo -e " SELECT   [service_name] + '://' + bucket AS full_bucket, count(*) as cnt FROM     [SRA_Main].[dbo].[SRAFiles] AS sf WITH ( NOLOCK), [SRA_Main].[dbo].[SRAFilesDomain] AS sfd WITH ( NOLOCK), [SRA_Main].[dbo].[SRAFilesLocation] AS sfl WITH ( NOLOCK) WHERE    sf.file_id = sfl.file_id AND sfl.domain_id = sfd.domain_id AND service_name IN ( 's3', 'gs', 'sra-sos') AND bucket LIKE 'sra-%' GROUP BY [service_name] + '://' + bucket ORDER BY full_bucket;\ngo\n" | \
    sqsh-ms-lb -m csv -h -S SRA_BATCH -U anyone -a 1 > "bucket_count.$DATE.csv"

# op_zq used by bigquery_annual
echo -e "SELECT acc, min(cast(sf.last_update as Date)) as min_date from [SRA_Main].[dbo].SRAFiles sf (nolock), [SRA_Main].[dbo].SRAFilesAnnotation sfa (nolock) where sf.file_id=sfa.file_id and annot_type='delite' and is_current=1 group by acc order by min_date, acc;\ngo\n" |\
    sqsh-ms-lb -m csv -h -S SRA_BATCH -U anyone -a 1 |\
    grep -v "Warning" > "op_zq_annot4.csv"

ZQCNT=$(wc -l op_zq_annot4.csv | cut -d' ' -f 1)

if [ "$ZQCNT" -lt 50171420 ]; then
    echo "$ZQCNT" | mailx -s "Strides Analytics: Low zq4 count $ZQCNT" vartanianmh@ncbi.nlm.nih.gov
else
    echo "ZQCNT is $ZQCNT"
fi

zstd -19 -f --rm -T4 ./sramain.*.csv

# Need to keep op_zq around for a while
find "$VASTFS"/sra_main/ -type f -name 'sramain*.zst' -mtime +10 -delete

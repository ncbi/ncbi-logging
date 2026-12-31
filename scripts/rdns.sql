-- Update uniq_ips below first
-- Run cloud_ips.py
-- sqlite3 < rdns.sql

.headers on
.bail on
.echo off

-- Speed inserts and updates at risk of corruption if system crashes
-- Since DB is temporary, we don't care
PRAGMA locking_mode = EXCLUSIVE;
PRAGMA synchronous = OFF;
PRAGMA journal_mode = MEMORY;
--PRAGMA temp_store = MEMORY;
--PRAGMA mmap_size = 100000000000;
PRAGMA analysis_limit=1000;
PRAGMA page_size = 32768;

drop table if exists uniq_ips;
create table uniq_ips (line JSON);

.separator "\t"

.print "Loading uniq_ips"
.import /netmnt/vast01/sra/strides_analytics/uniq_ips/uniq_ips  uniq_ips

select count(*) as uniq_ips_count from uniq_ips;
select * from uniq_ips limit 3;

drop table if exists rdns;
create table rdns (ip text, domain text);
.print "Creating rdns"
.timer once
insert into rdns (ip, domain) select distinct cast(json_extract(line, '$.remote_ip') as text), 'Unknown' as domain from uniq_ips;
drop table uniq_ips;

select * from rdns limit 3;
select count(*) as rdns_count_loaded from rdns;
.print "Indexing rdns"
.timer once
create unique index ip_idx on rdns(ip collate nocase);

drop table if exists cloud_ips_json;
create table cloud_ips_json(line text);
.print "Loading  cloud_ips.jsonl"
.import /netmnt/vast01/sra/strides_analytics/cloud_ips.jsonl cloud_ips_json

drop table if exists cloud_ips;
create table cloud_ips as
select json_extract(line, '$.ip') as ip,
       json_extract(line, '$.domain') as domain
    from cloud_ips_json;
select count(*) as cloud_ips from cloud_ips;
drop table cloud_ips_json;
.print "Indexing cloud_ips"
.timer once
create unique index cloud_ip_idx on cloud_ips(ip);

ANALYZE;

delete from rdns where ip in (select ip from cloud_ips);
select count(*) as rdns_count_cloud_ips_deleted from rdns;
insert into rdns select ip, domain from cloud_ips;
select count(*) as rdns_count_cloud_ips_inserted from rdns;
drop table cloud_ips;

--drop table if exists rdns_json;
--create table rdns_json (line text);
--.import /home/vartanianmh/ncbi-logging/scripts/rdns.jsonl rdns_json
--select count(*) as rdns_json_count from rdns_json;

--insert into rdns select json_extract(line, '$.ip') as ip, json_extract(line, '$.domain') as domain from rdns_json;
--drop table rdns_json;


delete from rdns where length(ip) > 100 or length(domain) > 100;

.schema
select count(*) as rdns_count from rdns;
--select * from rdns limit 5;
.timer off
select 'starting updates', datetime();

UPDATE RDNS
SET DOMAIN = 'googleusercontent.com (GCP)'
WHERE DOMAIN = 'Unknown'
  AND (IP LIKE '66.249.%'
       OR IP LIKE '34.94.%'
       OR IP LIKE '34.3.%'
       OR IP LIKE '34.4.%'
       OR IP LIKE '34.4%'
       OR IP LIKE '34.5%'
       OR IP LIKE '34.6%'
       OR IP LIKE '34.7%'
       OR IP LIKE '34.8%'
       OR IP LIKE '34.9%'
       OR IP LIKE '34.12%'
       OR IP LIKE '34.13%'
       OR IP LIKE '34.14%'
       OR IP LIKE '34.15%'
       OR IP LIKE '34.16%'
       OR IP LIKE '34.17%'
       OR IP LIKE '34.18%'
       OR IP LIKE '34.190.%'
       OR IP LIKE '34.191.%'
       OR IP LIKE '35.1%'
       OR IP LIKE '35.2%'
       OR IP LIKE '2600:1900:%');


UPDATE RDNS
SET DOMAIN = 'lrz.de'
WHERE IP = '129.187.44.107';


UPDATE RDNS
SET DOMAIN = 'sdjnptt.net.cn'
WHERE IP = '119.188.52.171';


UPDATE RDNS
SET DOMAIN = 'guangzhou.gd.cn (Guangzhou Beidian Network)'
WHERE IP LIKE '218.19.145.%' OR IP LIKE '218.17%';


UPDATE RDNS
SET DOMAIN = 'osaka-u.ac.jp'
WHERE IP = '133.1.63.238';


UPDATE RDNS
SET DOMAIN = 'u-tokyo.ac.jp (University of Tokyo)'
WHERE IP LIKE '202.175.1%'
or ip like '202.242.%'
or ip like '130.69.%';

update rdns
set domain = 'rcts.pt (University of Lisbon)'
where ip like '194.117.2%';

update rdns
set domain = 'essex.ac.uk (University of Essex)'
where ip like '155.245.%';

UPDATE RDNS
SET DOMAIN = 'cdc.gov (Centers for Disease Control and Prevention)'
WHERE IP LIKE '158.111.%';


UPDATE RDNS
SET DOMAIN = 'Uni-Bielefeld.DE'
WHERE IP LIKE '129.70.51.%';


UPDATE RDNS
SET DOMAIN = 'net.edu.cn (Shanghai Jiaotong University)'
WHERE IP like '202.120.%';


UPDATE RDNS
SET DOMAIN = 'zi.uzh.ch'
WHERE IP = '130.60.102.70';


UPDATE RDNS
SET DOMAIN = 'umab.umd.edu'
WHERE IP LIKE '134.192.%';


UPDATE RDNS
SET DOMAIN = 'chinanet.cn.net (ChinaNetCenter)'
WHERE IP LIKE '222.178.%'
  OR IP LIKE '14.104.%'
  OR IP LIKE '14.105.%'
  OR IP LIKE '14.106.%'
  OR IP LIKE '14.107.%'
  OR IP LIKE '14.108.%'
  OR IP LIKE '14.109.%'
  OR IP LIKE '14.110.%'
  OR IP LIKE '14.111.%'
  OR IP LIKE '27.15%'
  OR IP LIKE '36.48.%'
  OR IP LIKE '36.49.%'
  OR IP LIKE '49.6%'
  OR IP LIKE '49.7%'
  OR IP LIKE '49.8%'
  OR IP LIKE '49.9%'
  OR IP LIKE '58.208%'
  OR IP LIKE '58.209%'
  OR IP LIKE '58.210%'
  OR IP LIKE '58.211%'
  OR IP LIKE '58.212%'
  OR IP LIKE '58.213%'
  OR IP LIKE '58.214%'
  OR IP LIKE '58.215%'
  OR IP LIKE '58.216%'
  OR IP LIKE '58.217%'
  OR IP LIKE '58.218%'
  OR IP LIKE '58.219%'
  OR IP LIKE '58.220%'
  OR IP LIKE '58.221%'
  OR IP LIKE '58.222%'
  OR IP LIKE '58.223%'
  OR IP LIKE '60.188.%'
  OR IP LIKE '101.81.%'
  OR IP LIKE '106.108.%'
  OR IP LIKE '106.109.%'
  OR IP LIKE '106.110.%'
  OR IP LIKE '106.111.%'
  OR IP LIKE '106.112.%'
  OR IP LIKE '106.113.%'
  OR IP LIKE '106.114.%'
  OR IP LIKE '106.115.%'
  OR IP LIKE '106.116.%'
  OR IP LIKE '106.117.%'
  OR IP LIKE '106.118.%'
  OR IP LIKE '106.119.%'
  OR IP LIKE '110.8%'
  OR IP LIKE '110.90.%'
  OR IP LIKE '110.91.%'
  OR IP LIKE '110.184.%'
  OR IP LIKE '110.185.%'
  OR IP LIKE '110.186.%'
  OR IP LIKE '110.187.%'
  OR IP LIKE '110.188.%'
  OR IP LIKE '110.189.%'
  OR IP LIKE '110.190.%'
  OR IP LIKE '110.191.%'
  OR IP LIKE '113.6%'
  OR IP LIKE '113.7%'
  OR IP LIKE '113.8%'
  OR IP LIKE '113.9%'
  OR IP LIKE '114.96.%'
  OR IP LIKE '114.97.%'
  OR IP LIKE '114.98.%'
  OR IP LIKE '114.99.%'
  OR IP LIKE '114.100.%'
  OR IP LIKE '114.101.%'
  OR IP LIKE '114.102.%'
  OR IP LIKE '114.103.%'
  OR IP LIKE '114.104.%'
  OR IP LIKE '114.105.%'
  OR IP LIKE '114.106.%'
  OR IP LIKE '114.107.%'
  OR IP LIKE '114.23%'
  OR IP LIKE '115.234.%'
  OR IP LIKE '115.235.%'
  OR IP LIKE '115.236.%'
  OR IP LIKE '115.237.%'
  OR IP LIKE '115.238.%'
  OR IP LIKE '115.239.%'
  OR IP LIKE '115.48.%'
  OR IP LIKE '115.49.%'
  OR IP LIKE '115.50.%'
  OR IP LIKE '115.51.%'
  OR IP LIKE '115.52.%'
  OR IP LIKE '115.53.%'
  OR IP LIKE '115.54.%'
  OR IP LIKE '115.55.%'
  OR IP LIKE '115.56.%'
  OR IP LIKE '115.57.%'
  OR IP LIKE '115.58.%'
  OR IP LIKE '115.59.%'
  OR IP LIKE '115.60.%'
  OR IP LIKE '115.61.%'
  OR IP LIKE '115.62.%'
  OR IP LIKE '115.63.%'
  OR IP LIKE '115.201.%'
  OR IP LIKE '115.218.%'
  OR IP LIKE '115.219.%'
  OR IP LIKE '115.220.%'
  OR IP LIKE '115.221.%'
  OR IP LIKE '115.222.%'
  OR IP LIKE '116.16.%'
  OR IP LIKE '116.17.%'
  OR IP LIKE '116.17.%'
  OR IP LIKE '116.18.%'
  OR IP LIKE '116.19.%'
  OR IP LIKE '116.2%'
  OR IP LIKE '116.30.%'
  OR IP LIKE '116.31.%'
  OR IP LIKE '116.6.%'
  OR IP LIKE '117.24.%'
  OR IP LIKE '117.25.%'
  OR IP LIKE '117.26.%'
  OR IP LIKE '117.27.%'
  OR IP LIKE '117.28.%'
  OR IP LIKE '117.29.%'
  OR IP LIKE '117.30.%'
  OR IP LIKE '117.31.%'
  OR IP LIKE '117.64.%'
  OR IP LIKE '117.65.%'
  OR IP LIKE '117.66.%'
  OR IP LIKE '117.67.%'
  OR IP LIKE '117.68.%'
  OR IP LIKE '117.69.%'
  OR IP LIKE '117.70.%'
  OR IP LIKE '117.71.%'
  OR IP LIKE '117.8%'
  OR IP LIKE '117.9%'
  OR IP LIKE '118.112.%'
  OR IP LIKE '118.113.%'
  OR IP LIKE '118.114.%'
  OR IP LIKE '118.115.%'
  OR IP LIKE '118.116.%'
  OR IP LIKE '118.117.%'
  OR IP LIKE '118.118.%'
  OR IP LIKE '118.119.%'
  OR IP LIKE '119.78.%'
  OR IP LIKE '119.79.%'
  OR IP LIKE '121.204.%'
  OR IP LIKE '121.205.%'
  OR IP LIKE '121.206.%'
  OR IP LIKE '121.207.%'
  OR IP LIKE '121.224.%'
  OR IP LIKE '121.225.%'
  OR IP LIKE '121.226.%'
  OR IP LIKE '121.227.%'
  OR IP LIKE '121.228.%'
  OR IP LIKE '121.229.%'
  OR IP LIKE '121.230.%'
  OR IP LIKE '121.231.%'
  OR IP LIKE '121.232.%'
  OR IP LIKE '121.233.%'
  OR IP LIKE '121.234.%'
  OR IP LIKE '121.235.%'
  OR IP LIKE '121.236.%'
  OR IP LIKE '121.237.%'
  OR IP LIKE '121.238.%'
  OR IP LIKE '121.239.%'
  OR IP LIKE '122.2%'
  OR IP LIKE '140.250.%'
  OR IP LIKE '140.237.%'
  OR IP LIKE '144.255.%'
  OR IP LIKE '171.88.%'
  OR IP LIKE '171.89.%'
  OR IP LIKE '171.90.%'
  OR IP LIKE '171.91.%'
  OR IP LIKE '171.92.%'
  OR IP LIKE '171.93.%'
  OR IP LIKE '171.94.%'
  OR IP LIKE '171.95.%'
  OR IP LIKE '182.97.%'
  OR IP LIKE '182.98.%'
  OR IP LIKE '182.99.%'
  OR IP LIKE '182.100.%'
  OR IP LIKE '182.101.%'
  OR IP LIKE '182.102.%'
  OR IP LIKE '182.103.%'
  OR IP LIKE '182.104.%'
  OR IP LIKE '182.105.%'
  OR IP LIKE '182.106.%'
  OR IP LIKE '182.107.%'
  OR IP LIKE '182.108.%'
  OR IP LIKE '182.109.%'
  OR IP LIKE '182.110.%'
  OR IP LIKE '182.111.%'
  OR IP LIKE '182.144.%'
  OR IP LIKE '182.145.%'
  OR IP LIKE '182.146.%'
  OR IP LIKE '182.147.%'
  OR IP LIKE '182.148.%'
  OR IP LIKE '182.149.%'
  OR IP LIKE '182.150.%'
  OR IP LIKE '182.151.%'
  OR IP LIKE '183.141.%'
  OR IP LIKE '183.20.%'
  OR IP LIKE '183.4%'
  OR IP LIKE '183.5%'
  OR IP LIKE '218.9%'
  OR IP LIKE '219.129.%'
  OR IP LIKE '219.138.%'
  OR IP LIKE '219.139.%'
  OR IP LIKE '219.140.%'
  OR IP LIKE '220.243.135.%'
  OR IP LIKE '221.22%'
  OR IP LIKE '221.23%'
  OR IP LIKE '59.50.85.%'
  OR IP LIKE '60.162.%'
  OR IP LIKE '60.184.%'
  OR IP LIKE '61.146.%'
  OR IP LIKE '58.41.%'
  OR IP LIKE '14.23.%'
  OR IP LIKE '2409:8000%'
;

UPDATE RDNS
SET DOMAIN = 'pku.edu.cn'
WHERE IP LIKE '162.105.%';


UPDATE RDNS
SET DOMAIN = 'cstnet.cn (China Science Network)'
WHERE IP LIKE '159.226.%' OR IP LIKE '162.105.%' OR
IP LIKE '202.127.2%' OR IP LIKE '124.16.%' or IP LIKE '124.17.%'
OR IP LIKE '210.75.25%';


UPDATE RDNS
SET DOMAIN = 'crg.edu'
WHERE IP = '84.88.66.194';


UPDATE RDNS
SET DOMAIN = 'cityu.edu.hk'
WHERE IP LIKE '144.214.37.%';




UPDATE RDNS
SET DOMAIN = 'mdc-berlin.de'
WHERE IP LIKE '141.80.%';

UPDATE RDNS
SET DOMAIN='uni-kl.de (Technical University of Kaiserslautern)'
where ip like '131.246.%';


UPDATE RDNS
SET DOMAIN = 'yale.edu (Yale University)'
WHERE IP LIKE '192.31.2.%';


UPDATE RDNS
SET DOMAIN = 'duke.edu (Duke University)'
WHERE IP LIKE '152.16.%';


UPDATE RDNS
SET DOMAIN = 'utexas.edu (University of Texas)'
WHERE IP LIKE '206.76.%'
  OR IP LIKE'206.77.%'
OR IP LIKE '129.106.%'
OR IP LIKE '129.107.%'
OR IP LIKE '129.108.%'
OR IP LIKE '129.109.%'
OR IP LIKE '129.110.%'
OR IP LIKE '129.111.%'
OR IP LIKE '129.112.%'
OR IP LIKE '129.113.%'
OR IP LIKE '129.114.%'
OR IP LIKE '129.115.%'
OR IP LIKE '129.116.%'
OR IP LIKE '129.117.%'
OR IP LIKE '129.118.%'
OR IP LIKE '143.111.%';


UPDATE RDNS
SET DOMAIN = 'chinamobile.com'
WHERE IP LIKE '36.1%'
OR IP LIKE '39.12%'
OR IP LIKE '39.13%'
OR IP LIKE '39.14%'
OR IP LIKE '39.15%'
OR IP LIKE '39.16%'
OR IP LIKE '39.17%'
OR IP LIKE '39.18%'
OR IP LIKE '39.19%'
OR IP LIKE '39.20%'
OR IP LIKE '39.21%'
OR IP LIKE '39.22%'
OR IP LIKE '39.23%'
OR IP LIKE '39.24%'
OR IP LIKE '39.25%'
OR IP LIKE '111._.%'
OR IP LIKE '111.1_.%'
OR IP LIKE '111.2_.%'
OR IP LIKE '111.3%'
OR IP LIKE '111.4%'
OR IP LIKE '111.5%'
OR IP LIKE '111.6%'
OR IP LIKE '112.%'
OR IP LIKE '117.1%'
OR IP LIKE '120.2%'
OR IP LIKE '183.19%'
OR IP LIKE '183.2%'
OR IP LIKE '223.10%'
OR IP LIKE '223.64.%'
OR IP LIKE '223.65.%'
OR IP LIKE '223.66.%'
OR IP LIKE '223.67.%'
OR IP LIKE '223.68.%'
OR IP LIKE '223.69.%'
OR IP LIKE '223.7%'
OR IP LIKE '223.8%'
OR IP LIKE '223.9%'
OR IP LIKE '223.1%'
OR IP LIKE '111.5%'
OR IP LIKE '2409:8000%';






UPDATE RDNS
SET DOMAIN = 'chinaunicom.cn (China Unicom)'
WHERE IP LIKE '119.188.52.%'
  OR IP LIKE '14.204.%'
  OR IP LIKE '14.205.%'
  OR IP LIKE '14.23.%'
  OR IP LIKE '27.192.%'
  OR IP LIKE '27.193.%'
  OR IP LIKE '27.194.%'
  OR IP LIKE '27.195.%'
  OR IP LIKE '27.196.%'
  OR IP LIKE '27.197.%'
  OR IP LIKE '27.199.%'
  OR IP LIKE '27.199.%'
  OR IP LIKE '27.200.%'
  OR IP LIKE '27.201.%'
  OR IP LIKE '27.202.%'
  OR IP LIKE '27.203.%'
  OR IP LIKE '27.204.%'
  OR IP LIKE '27.205.%'
  OR IP LIKE '27.206.%'
  OR IP LIKE '27.207.%'
  OR IP LIKE '27.208.%'
  OR IP LIKE '27.209.%'
  OR IP LIKE '27.210.%'
  OR IP LIKE '27.211.%'
  OR IP LIKE '27.212.%'
  OR IP LIKE '27.213.%'
  OR IP LIKE '27.214.%'
  OR IP LIKE '27.215.%'
  OR IP LIKE '27.216.%'
  OR IP LIKE '27.217.%'
  OR IP LIKE '27.219.%'
  OR IP LIKE '27.220.%'
  OR IP LIKE '27.221.%'
  OR IP LIKE '27.222.%'
  OR IP LIKE '27.223.%'
  OR IP LIKE '42.22%'
  OR IP LIKE '42.23%'
  OR IP LIKE '42.176.%'
  OR IP LIKE '42.177.%'
  OR IP LIKE '42.178.%'
  OR IP LIKE '42.179.%'
  OR IP LIKE '42.180.%'
  OR IP LIKE '42.181.%'
  OR IP LIKE '42.182.%'
  OR IP LIKE '42.183.%'
  OR IP LIKE '60.12.%'
  OR IP LIKE '61.158.%'
  OR IP LIKE '101.64.%'
  OR IP LIKE '101.65.%'
  OR IP LIKE '101.66.%'
  OR IP LIKE '101.67.%'
  OR IP LIKE '101.68.%'
  OR IP LIKE '101.69.%'
  OR IP LIKE '101.70.%'
  OR IP LIKE '101.71.%'
  OR IP LIKE '114.119.%'
  OR IP LIKE '114.240.%'
  OR IP LIKE '114.241.%'
  OR IP LIKE '114.242.%'
  OR IP LIKE '114.243.%'
  OR IP LIKE '114.244.%'
  OR IP LIKE '114.245.%'
  OR IP LIKE '114.246.%'
  OR IP LIKE '114.247.%'
  OR IP LIKE '114.248.%'
  OR IP LIKE '114.249.%'
  OR IP LIKE '114.250.%'
  OR IP LIKE '114.251.%'
  OR IP LIKE '114.252.%'
  OR IP LIKE '114.253.%'
  OR IP LIKE '114.254.%'
  OR IP LIKE '114.255.%'
  OR IP LIKE '116.1%'
  OR IP LIKE '119.4.%'
  OR IP LIKE '119.5.%'
  OR IP LIKE '119.6.%'
  OR IP LIKE '119.7.%'
  OR IP LIKE '120.8%'
  OR IP LIKE '123.138.%'
  OR IP LIKE '123.15%'
  OR IP LIKE '123.139.%'
  OR IP LIKE '124.89.%'
  OR IP LIKE '124.161.%'
  OR IP LIKE '153.36.%'
  OR IP LIKE '153.37.%'
  OR IP LIKE '171.36.%'
  OR IP LIKE '171.37.%'
  OR IP LIKE '171.38.%'
  OR IP LIKE '171.39.%'
  OR IP LIKE '182.88.%'
  OR IP LIKE '182.89.%'
  OR IP LIKE '182.90.%'
  OR IP LIKE '182.91.%'
  OR IP LIKE '183.92.%'
  OR IP LIKE '183.93.%'
  OR IP LIKE '183.94.%'
  OR IP LIKE '183.95.%'
  OR IP LIKE '219.154.%'
  OR IP LIKE '219.155.%'
  OR IP LIKE '219.156.%'
  OR IP LIKE '219.157.%'
  OR IP LIKE '221.206.%'
  OR IP LIKE '211.9%'
  OR IP LIKE '175.4%';


UPDATE RDNS
SET DOMAIN = 'cshl.edu'
WHERE IP LIKE '143.48.%';


UPDATE RDNS
SET DOMAIN = 'jlu.edu.cn (Norman Berthune University of Medical Sciences)'
WHERE IP LIKE '202.198.%';


UPDATE RDNS
SET DOMAIN = 'einstein.yu.edu'
WHERE IP LIKE '47.19.%';


UPDATE RDNS
SET DOMAIN = 'jhu.edu (Johns Hopkins Medical Institutions)'
WHERE IP LIKE '162.129.%';

UPDATE RDNS
SET DOMAIN = 'jhuapl.edu (Johns Hopkins Applied Physics Laboratory)'
WHERE IP LIKE '128.244.%';

UPDATE RDNS
SET DOMAIN = 'Chung-ang University'
WHERE IP LIKE '165.194.%';


UPDATE RDNS
SET DOMAIN = 'chinatelcom.cn (China Telecom)'
WHERE IP LIKE '183.63.%'
OR IP LIKE '101.80.%'
OR IP LIKE '101.81.%'
OR IP LIKE '101.82.%'
OR IP LIKE '101.83.%'
OR IP LIKE '101.84.%'
OR IP LIKE '101.85.%'
OR IP LIKE '101.86.%'
OR IP LIKE '101.87.%'
OR IP LIKE '101.88.%'
OR IP LIKE '101.89.%'
OR IP LIKE '101.90.%'
OR IP LIKE '101.91.%'
OR IP LIKE '101.92.%'
OR IP LIKE '101.93.%'
OR IP LIKE '101.94.%'
OR IP LIKE '101.95.%'
OR IP LIKE '101.110.119.%'
OR IP LIKE '111.72.%'
OR IP LIKE '111.73.%'
OR IP LIKE '111.74.%'
OR IP LIKE '111.75.%'
OR IP LIKE '111.76.%'
OR IP LIKE '111.77.%'
OR IP LIKE '111.78.%'
OR IP LIKE '111.79.%'
OR IP LIKE '113.128.%'
OR IP LIKE '113.129.%'
OR IP LIKE '114.8%'
OR IP LIKE '114.9%'
OR IP LIKE '171.2%'
OR IP LIKE '171.60.%'
OR IP LIKE '171.61.%'
OR IP LIKE '171.62.%'
OR IP LIKE '171.63.%'
OR IP LIKE '113.9%'
OR IP LIKE '113.10%'
OR IP LIKE '113.11%'
OR IP LIKE '113.120%'
OR IP LIKE '113.121%'
OR IP LIKE '113.122%'
OR IP LIKE '113.123%'
OR IP LIKE '113.124%'
OR IP LIKE '113.125%'
OR IP LIKE '113.126%'
OR IP LIKE '113.127%'
OR IP LIKE '115.215.%'
OR IP LIKE '117.60.%'
OR IP LIKE '117.61.%'
OR IP LIKE '117.62.%'
OR IP LIKE '117.63.%'
OR IP LIKE '119.128.%'
OR IP LIKE '119.129.%'
OR IP LIKE '119.130.%'
OR IP LIKE '119.131.%'
OR IP LIKE '119.132.%'
OR IP LIKE '119.133.%'
OR IP LIKE '119.134.%'
OR IP LIKE '119.135.%'
OR IP LIKE '119.136.%'
OR IP LIKE '119.137.%'
OR IP LIKE '119.138.%'
OR IP LIKE '119.139.%'
OR IP LIKE '119.140.%'
OR IP LIKE '119.141.%'
OR IP LIKE '119.142.%'
OR IP LIKE '119.143.%'
OR IP LIKE '119.180.%'
OR IP LIKE '119.181.%'
OR IP LIKE '119.182.%'
OR IP LIKE '119.183.%'
OR IP LIKE '120.3%'
OR IP LIKE '123.180%'
OR IP LIKE '123.181%'
OR IP LIKE '123.182%'
OR IP LIKE '123.183%'
OR IP LIKE '124.112.%'
OR IP LIKE '124.113.%'
OR IP LIKE '125.73.%'
OR IP LIKE '125.80.%'
OR IP LIKE '125.81.%'
OR IP LIKE '125.82.%'
OR IP LIKE '125.83.%'
OR IP LIKE '125.84.%'
OR IP LIKE '125.85.%'
OR IP LIKE '125.86.%'
OR IP LIKE '125.87.%'
OR IP LIKE '144.12.%'
OR IP LIKE '180.16%'
OR IP LIKE '180.96.%'
OR IP LIKE '180.97.%'
OR IP LIKE '180.98.%'
OR IP LIKE '180.99.%'
OR IP LIKE '180.100.%'
OR IP LIKE '180.101.%'
OR IP LIKE '180.102.%'
OR IP LIKE '180.103.%'
OR IP LIKE '180.104.%'
OR IP LIKE '180.105.%'
OR IP LIKE '180.106.%'
OR IP LIKE '180.107.%'
OR IP LIKE '180.108.%'
OR IP LIKE '180.109.%'
OR IP LIKE '180.110.%'
OR IP LIKE '180.111.%'
OR IP LIKE '180.112.%'
OR IP LIKE '180.113.%'
OR IP LIKE '180.114.%'
OR IP LIKE '180.115.%'
OR IP LIKE '180.116.%'
OR IP LIKE '180.117.%'
OR IP LIKE '180.118.%'
OR IP LIKE '180.119.%'
OR IP LIKE '180.120.%'
OR IP LIKE '180.121.%'
OR IP LIKE '180.122.%'
OR IP LIKE '180.123.%'
OR IP LIKE '180.124.%'
OR IP LIKE '180.125.%'
OR IP LIKE '180.126.%'
OR IP LIKE '180.127.%'
OR IP LIKE '182.32.%'
OR IP LIKE '182.33.%'
OR IP LIKE '182.34.%'
OR IP LIKE '182.35.%'
OR IP LIKE '182.36.%'
OR IP LIKE '182.37.%'
OR IP LIKE '182.38.%'
OR IP LIKE '182.39.%'
OR IP LIKE '182.40.%'
OR IP LIKE '182.41.%'
OR IP LIKE '182.42.%'
OR IP LIKE '182.43.%'
OR IP LIKE '182.44.%'
OR IP LIKE '182.45.%'
OR IP LIKE '182.46.%'
OR IP LIKE '182.47.%'
OR IP LIKE '182.129.%'
OR IP LIKE '182.130.%'
OR IP LIKE '182.131.%'
OR IP LIKE '182.132.%'
OR IP LIKE '182.133.%'
OR IP LIKE '182.134.%'
OR IP LIKE '182.135.%'
OR IP LIKE '182.136.%'
OR IP LIKE '182.137.%'
OR IP LIKE '182.138.%'
OR IP LIKE '182.139.%'
OR IP LIKE '182.140.%'
OR IP LIKE '182.141.%'
OR IP LIKE '182.142.%'
OR IP LIKE '182.143.%'
OR IP LIKE '222.208%'
OR IP LIKE '222.209%'
OR IP LIKE '222.210%'
OR IP LIKE '222.211%'
OR IP LIKE '222.212%'
OR IP LIKE '222.213%'
OR IP LIKE '222.214%'
OR IP LIKE '222.215%'
OR IP LIKE '222.188.%'
OR IP LIKE '223.240.%'
OR IP LIKE '223.241.%'
OR IP LIKE '223.242.%'
OR IP LIKE '223.243.%'
OR IP LIKE '223.244.%'
OR IP LIKE '223.245.%'
OR IP LIKE '223.246.%'
OR IP LIKE '223.247.%'
OR IP LIKE '125.123.%'
OR IP LIKE '58.4%'
OR IP LIKE '58.5%'
OR IP LIKE '183.16%';



UPDATE RDNS
SET DOMAIN = 'Oklahoma State University'
WHERE IP LIKE '192.31.83.%';


UPDATE RDNS
SET DOMAIN = 'fhcrc.org (Fred Hutchinson Cancer Research Center)'
WHERE IP LIKE '140.107.%';


UPDATE RDNS
SET DOMAIN = 'nus.edu.sg (National University of Singapore)'
WHERE IP LIKE '137.132.%' or ip like '155.69.%';

UPDATE RDNS
SET DOMAIN = 'modares.acir (Tarbiat-Modares University'
WHERE IP LIKE '194.225.1%';


UPDATE RDNS
SET DOMAIN = 'mitre.org (MITRE)'
WHERE IP LIKE '192.80.55.%';


UPDATE RDNS
SET DOMAIN = 'chop.edu (Children''s Hospital of Philadelphia)'
WHERE IP LIKE '159.14.%';


UPDATE RDNS
SET DOMAIN = 'unibas.ch (Universitaet Basel)'
WHERE IP LIKE '131.152.%';


UPDATE RDNS
SET DOMAIN = 'umass.edu (University of Massachusetts Amherst)'
WHERE IP LIKE '205.172.16%';


UPDATE RDNS
SET DOMAIN = 'uga.edu (University of Georgia)'
WHERE IP LIKE '128.192.%';

UPDATE RDNS
set DOMAIN = 'Georgia Institute of Technology (gatech.edu)'
where IP lIKE '128.61.%';

UPDATE RDNS
SET DOMAIN = 'net.edu.cn (Shanghai Jiaotong University)'
WHERE IP LIKE '202.120.4%';


UPDATE RDNS
SET DOMAIN = 'sdstate.edu (South Dakota State University)'
WHERE IP LIKE '137.216.%';


UPDATE RDNS
SET DOMAIN = 'clemson.edu'
WHERE IP LIKE '205.186.62.%';


UPDATE RDNS
SET DOMAIN = 'harvard.edu (Longwood Medical)'
WHERE IP LIKE '134.174.%';


UPDATE RDNS
SET DOMAIN = 'harvard.edu (Harvard University)'
WHERE IP LIKE '140.247.%';


UPDATE RDNS
SET DOMAIN = 'ucsd.edu (UCSD)'
WHERE IP LIKE '169.228.%';


UPDATE RDNS
SET DOMAIN = 'georgetown.edu (Georgetown University)'
WHERE DOMAIN LIKE '%georgetown.edu%';


UPDATE RDNS
SET DOMAIN = 'msu.edu (Michigan State University)'
WHERE DOMAIN LIKE '%msu.edu%'
or IP LIKE '35.8.%'
or IP LIKE '35.9.%'
or IP LIKE '35.10.%';


UPDATE RDNS
SET DOMAIN = 'dtu.dk (Technical University of Denmark)'
WHERE DOMAIN LIKE '%dtu.dk%';

UPDATE RDNS
SET DOMAIN = 'nih.ac.jp (Japan National Institute of Genetics)'
WHERE IP LIKE '133.39.%' OR IP LIKE '133.103.%';

UPDATE RDNS
SET DOMAIN = 'ocn.ad.jp (Japan Open Computer Network)'
WHERE IP LIKE '153.24%';

UPDATE RDNS
SET DOMAIN = 'br.kr (Korea Telecom)'
WHERE IP LIKE '218.15%';


UPDATE RDNS
SET DOMAIN = 'Fundacio Privada Centre de Regulacio Genomica'
WHERE IP LIKE '84.88.66.%';


UPDATE RDNS
SET DOMAIN = 'Paris VII Denis Diderot University'
WHERE IP LIKE '81.194.28.%';


UPDATE RDNS
SET DOMAIN = 'uconn.edu (Connecticut Education Network)'
WHERE IP LIKE '162.221.11.%'
OR IP LIKE '155.37.%'
OR IP LIKE '64.251.%';


UPDATE RDNS
SET DOMAIN = 'psu.edu (Penn State University)'
WHERE IP LIKE '128.118.%'
OR IP LIKE '104.38%'
OR IP LIKE '104.39%';


UPDATE RDNS
SET DOMAIN = 'Marine Biological Laboratory'
WHERE IP LIKE '192.152.118.%';


UPDATE RDNS
SET DOMAIN = 'Seoul National University'
WHERE IP LIKE '147.47.%';


UPDATE RDNS
SET DOMAIN = 'ucdavis.edu (University of California Davis)'
WHERE IP LIKE '128.120.%';

UPDATE RDNS
SET DOMAIN = 'ucsd.edu (University of California San Diego)'
WHERE IP LIKE '137.110.%';


UPDATE RDNS
SET DOMAIN = 'uchicago.edu (University of Chicago)'
WHERE IP LIKE '128.135.%'
OR IP LIKE '192.170.%';


UPDATE RDNS
SET DOMAIN = 'hawaii.edu (University of Hawaii)'
WHERE IP LIKE '168.105.%';


UPDATE RDNS
SET DOMAIN = 'nazu.edu (Northern Arizona University)'
WHERE IP LIKE '134.114.%'
or IP LIKE '206.207.50.%';


UPDATE RDNS
SET DOMAIN = 'georgetown.edu (Georgetown University)'
WHERE IP LIKE '141.161.13.%';


UPDATE RDNS
SET DOMAIN = 'gsk.com (GlaxoSmithKline)'
WHERE IP LIKE '152.51.%';


UPDATE RDNS
SET DOMAIN = 'dartmouth.edu (Dartmouth College)'
WHERE IP LIKE '129.170.%';


UPDATE RDNS
SET DOMAIN = 'roche.com (Hoffmann LaRoche)'
WHERE IP LIKE '196.3.5%';


UPDATE RDNS
SET DOMAIN = 'psc.edu (Pittsburgh Supercomputing Center)'
WHERE IP LIKE '128.182.%';


UPDATE RDNS
SET DOMAIN = 'mit.edu (MIT)'
WHERE
IP LIKE '18.0.%'
or IP LIKE '18.1.%'
or IP LIKE '18.2.%'
or IP LIKE '18.3.%'
or IP LIKE '18.4.%'
or IP LIKE '18.5.%'
or IP LIKE '18.6.%'
or IP LIKE '18.7.%'
or IP LIKE '18.9.%'
or IP LIKE '18.9.%'
or IP LIKE '18.10.%'
or IP LIKE '18.11.%'
or IP LIKE '18.12.%'
or IP LIKE '18.13.%'
or IP LIKE '18.14.%'
or IP LIKE '18.15.%'
or IP LIKE '18.16.%'
or IP LIKE '18.17.%'
or IP LIKE '18.18.%'
or IP LIKE '18.19.%'
or IP LIKE '18.20.%'
or IP LIKE '18.21.%'
or IP LIKE '18.22.%'
or IP LIKE '18.23.%'
or IP LIKE '18.24.%'
or IP LIKE '18.25.%'
or IP LIKE '18.26.%'
or IP LIKE '18.27.%'
or IP LIKE '18.28.%'
or IP LIKE '18.29.%'
or IP LIKE '18.30.%'
or IP LIKE '18.31.%';

UPDATE RDNS
SET DOMAIN = 'cnnic.ch (Nongkeyuan Science & Technology Information)'
WHERE IP LIKE '210.73.154.%';


UPDATE RDNS
SET DOMAIN = 'njhelath.org (National Jewish Medical and Research Center Corporation)'
WHERE IP LIKE '205.143.248.%';


UPDATE RDNS
SET DOMAIN = 'ucalgary.ca (University of Calgary)'
WHERE IP LIKE '136.159.%';


UPDATE RDNS
SET DOMAIN = 'cannantv.tv (Cable Of The Carolinas Inc)'
WHERE IP LIKE '72.46.72.%';


UPDATE RDNS
SET DOMAIN = 'bostongene.com (BostonGene)'
WHERE IP = '104.130.59.32';


UPDATE RDNS
SET DOMAIN = 'Helmholtz Zentrum Muenchen'
WHERE IP LIKE '146.107.%';


UPDATE RDNS
SET DOMAIN = 'niehs.nih.gov (National Institute of Environmental Health Sciences)'
where ip like '157.98.%';

UPDATE RDNS
SET DOMAIN = 'nlm.nih.gov (NLM)'
WHERE IP LIKE '10.10.8%' OR IP LIKE '130.14.%';

UPDATE RDNS
SET DOMAIN = 'ncbi.nlm.nih.gov (NCBI)'
WHERE IP='52.54.203.43' OR IP='35.245.245.236' or IP='35.245.169.105'
or IP='35.245.47.214' or IP='34.85.237.116';

UPDATE RDNS
SET DOMAIN = 'nih.gov (NIH)'
WHERE IP LIKE '128.231.%' OR IP LIKE '156.40.2%'
OR IP LIKE '165.112.%'
OR IP LIKE '137.187.%'
OR IP LIKE '2607:f220:%';

UPDATE RDNS
SET DOMAIN = 'AWS (nih.gov)'
WHERE IP in (
'18.204.214.171',
'52.54.203.43',
'18.209.227.133',
'54.80.162.14',
'54.196.109.116',
'34.204.8.225',
'34.229.225.83',
'34.229.253.6',
'3.87.29.66',
'54.173.227.104',
'54.158.141.198',
'3.93.25.55',
'54.91.143.171',
'54.159.113.146',
'54.224.108.6',
'54.224.55.230',
'54.91.34.211',
'3.81.98.125',
'54.204.135.12',
'54.159.99.93',
'54.196.109.116',
'35.173.203.167',
'3.235.67.38',
'3.235.254.77',
'3.235.179.45',
'18.232.124.13',
'3.235.238.129',
'3.239.50.228',
'35.173.36.232',
'44.192.44.42',
'3.236.212.114',
'3.238.200.156',
'34.204.196.62',
'3.236.112.42',
'34.232.62.32',
'3.238.73.202',
'18.232.55.127',
'3.237.9.208',
'18.209.30.26',
'18.206.99.152',
'34.230.60.147',
'54.174.130.92',
'18.212.103.117',
'3.85.147.25',
'3.89.145.92',
'35.245.28.1',
'35.221.18.10',
'35.230.184.180',
'52.90.213.107',
'18.234.115.80',
'3.85.89.69',
'3.92.161.116',
'3.85.192.173',
'18.206.243.108',
'54.80.250.57'
);

UPDATE RDNS
SET DOMAIN = 'xlate.ufl.edu (University of Florida)'
WHERE IP LIKE '128.227.%';


UPDATE RDNS
SET DOMAIN = 'verizonbusiness.com (Verizon Business)'
WHERE IP LIKE '65.196.%'
or ip like '71.174.%'
or IP LIKE '108.4%'
or ip like '72.87.%'
or ip like '72.88.%'
or ip like '72.89.%'
or ip like '72.90.%'
or ip like '72.91.%'
or ip like '72.92.%'
or ip like '173.6%'
or ip like '173.7%'
or ip like '100.0.%'
or ip like '100.1.%'
or ip like '100.2.%'
or ip like '100.3.%'
or ip like '100.4.%'
or ip like '100.5.%'
or ip like '100.6.%'
or ip like '100.7.%'
or ip like '100.9.%'
or ip like '100.9.%'
or ip like '100.10.%'
or ip like '100.11.%'
or ip like '100.12.%'
or ip like '100.13.%'
or ip like '100.14.%'
or ip like '100.15.%'
or ip like '100.16.%'
or ip like '100.17.%'
or ip like '100.18.%'
or ip like '100.19.%'
or ip like '100.32.%'
or ip like '100.33.%'
or ip like '100.34.%'
or ip like '100.35.%'
or ip like '100.36.%'
or ip like '100.37.%'
or ip like '100.38.%'
or ip like '100.39.%'
or ip like '100.40.%'
or ip like '100.41.%'
or ip like '2600:40%'
or ip like '2600:100%'
or ip like '2600:101%'
;


-- level 3 is 4.0 - 4.127
UPDATE RDNS
SET DOMAIN = 'level3.com (Level 3 Communications)'
WHERE ip LIKE '8.29.8%'
or ip like '4.%'
or ip like '4.0.%'
or ip like '4.1.%'
or ip like '4.2.%'
or ip like '4.3.%'
or ip like '4.4.%'
or ip like '4.5.%'
or ip like '4.6.%'
or ip like '4.7.%'
or ip like '4.8.%'
or ip like '4.9.%'
or ip like '4.1%'
;
--Azure will take 4.128-255


UPDATE RDNS
SET DOMAIN = 'rcn.net (RCN Corporation)'
WHERE IP LIKE '207.237.188.%';

UPDATE RDNS
SET DOMAIN = 't-mobile.com (T-Mobile USA)'
WHERE
IP LIKE '172.3%'
OR IP LIKE '172.4%'
OR IP LIKE '172.5%'
OR IP LIKE '172.6%'
OR IP LIKE '2607:fb9%';


UPDATE RDNS
SET DOMAIN = 'IANA Reserved (ncbi.nlm.nih.gov)'
WHERE IP LIKE '0.%'
  OR IP LIKE '10.%'
  OR IP LIKE '100.64.%'
  OR IP LIKE '100.65.%'
  OR IP LIKE '100.66.%'
  OR IP LIKE '100.67.%'
  OR IP LIKE '100.69.%'
  OR IP LIKE '100.69.%'
  OR IP LIKE '100.70.%'
  OR IP LIKE '100.71.%'
  OR IP LIKE '100.72.%'
  OR IP LIKE '100.73.%'
  OR IP LIKE '100.74.%'
  OR IP LIKE '100.75.%'
  OR IP LIKE '100.76.%'
  OR IP LIKE '100.77.%'
  OR IP LIKE '100.79.%'
  OR IP LIKE '100.79.%'
  OR IP LIKE '100.80%'
  OR IP LIKE '100.81%'
  OR IP LIKE '100.82%'
  OR IP LIKE '100.83%'
  OR IP LIKE '100.84%'
  OR IP LIKE '100.85%'
  OR IP LIKE '100.86%'
  OR IP LIKE '100.87%'
  OR IP LIKE '100.88%'
  OR IP LIKE '100.89%'
  OR IP LIKE '100.90%'
  OR IP LIKE '100.91%'
  OR IP LIKE '100.92%'
  OR IP LIKE '100.93%'
  OR IP LIKE '100.94%'
  OR IP LIKE '100.95%'
  OR IP LIKE '100.96%'
  OR IP LIKE '100.97%'
  OR IP LIKE '100.98%'
  OR IP LIKE '100.99%'
  OR IP LIKE '100.100%'
  OR IP LIKE '100.101%'
  OR IP LIKE '100.102%'
  OR IP LIKE '100.103%'
  OR IP LIKE '100.104%'
  OR IP LIKE '100.105%'
  OR IP LIKE '100.106%'
  OR IP LIKE '100.107%'
  OR IP LIKE '100.108%'
  OR IP LIKE '100.109%'
  OR IP LIKE '100.110%'
  OR IP LIKE '100.111%'
  OR IP LIKE '100.112%'
  OR IP LIKE '100.113%'
  OR IP LIKE '100.114%'
  OR IP LIKE '100.115%'
  OR IP LIKE '100.116%'
  OR IP LIKE '100.117%'
  OR IP LIKE '100.118%'
  OR IP LIKE '100.119%'
  OR IP LIKE '100.120%'
  OR IP LIKE '100.121%'
  OR IP LIKE '100.122%'
  OR IP LIKE '100.123%'
  OR IP LIKE '100.124%'
  OR IP LIKE '100.125%'
  OR IP LIKE '100.126%'
  OR IP LIKE '100.127%'
  OR IP LIKE '127.%'
  OR IP LIKE '169.254.%'
  OR IP LIKE '172.16.%'
  OR IP LIKE '172.17.%'
  OR IP LIKE '172.18.%'
  OR IP LIKE '172.19.%'
  OR IP LIKE '172.20.%'
  OR IP LIKE '172.21.%'
  OR IP LIKE '172.22.%'
  OR IP LIKE '172.23.%'
  OR IP LIKE '172.24.%'
  OR IP LIKE '172.25.%'
  OR IP LIKE '172.26.%'
  OR IP LIKE '172.27.%'
  OR IP LIKE '172.28.%'
  OR IP LIKE '172.29.%'
  OR IP LIKE '172.30.%'
  OR IP LIKE '172.31.%'
  OR IP LIKE '192.0.%'
  OR IP LIKE '192.168.%'
  OR IP LIKE '2002:%'
  OR IP LIKE 'fda3:%';

UPDATE RDNS
SET DOMAIN = 'ovh.com (OVH Cloud)'
WHERE IP LIKE '91.121.%';

UPDATE RDNS
SET DOMAIN = 'sursara.nl (Science Park Watergraafsmeer)'
WHERE IP LIKE '145.100.4%'
OR IP LIKE '145.101.3';


UPDATE RDNS
SET DOMAIN = 'bcm.edu (Baylor College of Medicine)'
WHERE IP LIKE '128.249.%';


UPDATE RDNS
SET DOMAIN = 'rothamsted.ac.uk (Rothamsted Research Institute)'
WHERE IP LIKE '149.155.2%';


UPDATE RDNS
SET DOMAIN = 'meiji.acp.jp (Meiji University)'
WHERE IP LIKE '133.26.%';


UPDATE RDNS
SET DOMAIN = 'rockefeller.edu (The Rockefeller University)'
WHERE IP LIKE '128.85.%'
  OR IP LIKE '129.85.%';


UPDATE RDNS
SET DOMAIN = 'usf.edu (University of South Florida)'
WHERE IP LIKE '131.247.%';


UPDATE RDNS
SET DOMAIN = 'celgene.ca (Celgene Corporation)'
WHERE IP LIKE '38.99.110.%'
  OR IP LIKE '173.227.5.%';


UPDATE RDNS
SET DOMAIN = 'unam.mx (Universidad Nacional Autonoma de Mexico)'
WHERE IP LIKE '132.247.%';


UPDATE RDNS
SET DOMAIN = 'si.edu (Smithsonian Institution)'
WHERE IP LIKE '160.111.%';


UPDATE RDNS
SET DOMAIN = 'uky.edu (University of Kentucky)'
WHERE IP LIKE '128.163.%';


UPDATE RDNS
SET DOMAIN = 'utoronto.ca (University of Toronto)'
WHERE IP LIKE '142.1.%';


UPDATE RDNS
SET DOMAIN = 'usc.edu (University of Southern California)'
WHERE IP LIKE '128.125.%';


UPDATE RDNS
SET DOMAIN = 'uw.edu (University of Washington)'
WHERE IP LIKE '128.208.%';

UPDATE RDNS
SET DOMAIN='wustl.edu (Washington University)'
WHERE IP LIKE '128.252.%';


UPDATE RDNS
SET DOMAIN = 'sdsu.edu (San Diego State University)'
WHERE IP LIKE '130.191.%';


UPDATE RDNS
SET DOMAIN = 'net.edu.cn (Central South University (Changsha)'
WHERE IP LIKE '122.207.8%';


UPDATE RDNS
SET DOMAIN = 'unige.ch (University of Geneva)'
WHERE IP LIKE '129.194.%';


UPDATE RDNS
SET DOMAIN = 'illinois.edu (University of Illinois)'
WHERE IP LIKE '128.174.%' OR IP LIKE '141.142.%';


UPDATE RDNS
SET DOMAIN = 'cchmc.org (Childrens Hospital Medical Center Cincinnati)'
WHERE IP LIKE '205.142.19%';


UPDATE RDNS
SET DOMAIN = 'nd.edu (University of Notre Dame)'
WHERE IP LIKE '129.74.%';


UPDATE RDNS
SET DOMAIN = 'uq.edu.au (University of Queensland)'
WHERE IP LIKE '130.102.%'
OR IP LIKE  '203.101.%';


UPDATE RDNS
SET DOMAIN = 'nkn.in (Dayalbagh Educational Institute)'
WHERE IP LIKE '14.139.57.%';


UPDATE RDNS
SET DOMAIN = 'uni-bielefeld.de (Universitaet Bielefeld)'
WHERE IP LIKE '129.70.%';


UPDATE RDNS
SET DOMAIN = 'um.edu.mo (University of Macau)'
WHERE IP LIKE '161.64.%';

UPDATE RDNS
SET DOMAIN = 'bell.ca (Bell Canada)'
WHERE IP LIKE '205.200.%';

UPDATE RDNS
SET DOMAIN = 'csiro.au (Commonwealth Scientific and Industrial Research Organisation)'
WHERE IP LIKE '152.83.%';

UPDATE RDNS
SET DOMAIN = 'brown.edu (Brown University)'
WHERE IP LIKE '138.16.%';

UPDATE RDNS
SET DOMAIN = 'ut.ee (University of Tartu, Estonia)'
WHERE IP LIKE '193.40.12.%' OR IP LIKE '193.40.23.%';

UPDATE RDNS
SET DOMAIN = 'nevada.edu (Nevada System of Higher Education)'
WHERE IP LIKE '131.216.%';

UPDATE RDNS
SET DOMAIN = 'IRON (Idaho Regional Optical Network)'
WHERE IP LIKE '74.118.2%';

UPDATE RDNS
SET DOMAIN = 'bit.nl (Keygene N.V.)'
WHERE IP LIKE '213.136.28.%';

UPDATE RDNS
SET DOMAIN = 'comcast.net (Comcast Cable)'
WHERE IP LIKE '69.140.%' or IP LIKE '69.251.%'
or ip like '2601:6%';

UPDATE RDNS
SET DOMAIN = 'toh.ca (The Ottawa Hospital)'
WHERE IP LIKE '204.187.3%';


UPDATE RDNS
SET DOMAIN = 'technion.ac.il (Technion - Technolog Institute)'
WHERE IP LIKE '132.68.%' or IP like '132.69.%';

UPDATE RDNS
SET DOMAIN = 'nchc.org.tw (Taiwan National Center for High-performance computing)'
WHERE IP LIKE '140.110.%';

UPDATE RDNS
SET DOMAIN = 'nscc.sg (Singapore National Supercomputing Centre)'
WHERE IP LIKE '103.72.192.%';

UPDATE RDNS
SET DOMAIN = 'net.edu.cn (University of Science and Technology of China)'
WHERE IP LIKE '211.86.1%';

UPDATE RDNS
SET DOMAIN = 'cuhk.edu.hk (The Chinese University of Hong Kong)'
WHERE IP LIKE '137.189.%';

UPDATE RDNS
SET DOMAIN = 'ccf.org (Cleveland Clinic)'
WHERE IP LIKE '139.137.%';

UPDATE RDNS
SET DOMAIN = 'kreonet.net (Korea Research Environment Open Network)'
WHERE IP LIKE '134.75.%';

UPDATE RDNS
SET DOMAIN = 'unab.cl (Universidad Nacional Andres Bello)'
WHERE IP LIKE '200.27.72.%';

UPDATE RDNS
SET DOMAIN = 'net.edu.cn (Huazhong Agricultural University)'
WHERE IP LIKE '218.199.68.%';

UPDATE RDNS
SET DOMAIN = 'sickkids.ca (The Hospital for Sick Children)'
WHERE IP LIKE '192.75.158.%';

UPDATE RDNS
SET DOMAIN = 'dfn.de (Max-Planck-Institut fuer Pflanzenzuechtungsforschung)'
WHERE IP LIKE '195.37.46.%';

UPDATE RDNS
SET DOMAIN = 'gwu.edu (The George Washington University)'
WHERE IP LIKE '161.253.%';

UPDATE RDNS
SET DOMAIN = 'nyu.edu (New York University)'
WHERE IP LIKE '216.165.%';

UPDATE RDNS
SET DOMAIN = 'stonybrook.edu (State University of New York at Stony Brook)'
WHERE IP LIKE '130.245.%';

UPDATE RDNS
SET DOMAIN = 'embl.org (European Molecular Biology Laboratory)'
WHERE IP LIKE '194.94.4%'
OR IP LIKE '185.111.6%';

UPDATE RDNS
SET DOMAIN = 'kaust.edu.sa (King Abdullah University of Science and Technology)'
WHERE IP LIKE '109.171.137.%';

UPDATE RDNS
SET DOMAIN = 'hanyang.ac.kr (Hanyang Univeristy)'
WHERE IP LIKE '166.104.%';

UPDATE RDNS
SET DOMAIN = 'IDbyDNA.com (IDbyDNA Inc.)'
WHERE IP LIKE '38.142.232.%' or IP LIKE '65.126.68.%';

--UPDATE RDNS
--SET DOMAIN = 'utah.edu (University of Utah)'
--WHERE IP LIKE '2604:c340:%';
UPDATE RDNS
SET DOMAIN = 'utah.edu (University of Utah)'
where IP LIKE '155.101.%' OR IP LIKE '204.99.128.%' OR IP LIKE '128.110.%';

UPDATE RDNS
SET DOMAIN = 'ohsu.edu (Oregon Health & Science University)'
WHERE IP LIKE '137.53.%';

UPDATE RDNS
SET DOMAIN = 'cox.com (Cox Communications Inc.)'
WHERE IP LIKE '98.17%' OR IP LIKE '98.18%'
or IP LIKE '2600:88%';

UPDATE RDNS
SET DOMAIN = 'icr.ac.uk (Institute of Cancer Research)'
WHERE IP LIKE '194.80.195.%';

UPDATE RDNS
SET DOMAIN = 'nic.or.kr (Koeran National Infomation Society Agency)'
WHERE IP LIKE '103.22.220.%' or IP LIKE '103.22.221.%' or
        IP LIKE '103.22.222.%' or IP LIKE '103.22.223.%';

UPDATE RDNS
SET DOMAIN='umich.edu (University of Michigan)'
WHERE IP like '141.214.%';

UPDATE RDNS
SET DOMAIN='uc.edu (University of Cincinnati)'
WHERE IP like '129.137.%';

UPDATE RDNS
SET DOMAIN='monash.edu (Monash University)'
WHERE IP like '118.138.%';

UPDATE RDNS
SET DOMAIN='sdsc.edu (San Diego Supercomputer Center)'
WHERE IP like '132.249.%' or ip like '198.202.%';

UPDATE RDNS
SET DOMAIN='ebi.ac.uk (European Bioinformatics Institute)'
WHERE IP like '193.62.19%';


UPDATE RDNS
SET DOMAIN='ufpa.br (Universidade Federal do Para)'
WHERE IP like '200.239.%';

UPDATE RDNS
SET DOMAIN='UPenn.edu (University of Pennsylvania)'
WHERE IP like '128.91.%'
OR IP LIKE '130.91.%';

UPDATE RDNS
SET DOMAIN='Pennsylvania State University (psu.edu)'
where IP LIKE '146.186.%';

UPDATE RDNS
SET DOMAIN='mcgill.ca (McGill University)'
where IP like '132.216.%';

UPDATE RDNS
SET DOMAIN='uni-koeln.de (University of Cologne)'
where IP like '134.95.%';

UPDATE RDNS
SET DOMAIN='pitt.edu (University of Pittsburgh)'
where IP like '130.49.%'
or ip like '136.142.%';

UPDATE RDNS
SET DOMAIN='tohoku.ac.jp (Tohoku University)'
where IP like '130.34.%';

UPDATE RDNS
SET DOMAIN='uni-bonn.de (University of Bonn)'
where IP like '131.220.%';

UPDATE RDNS
SET DOMAIN='unil.ch (University of Lausanne)'
where IP like '130.223.%';

UPDATE RDNS
SET DOMAIN='epfl.ch (Swiss Federal Institute of Technology)'
where IP LIKE '128.178.%' OR IP LIKE '128.179.%';

UPDATE RDNS
set DOMAIN='lilly.com (Eli Lilly and Company)'
where ip like '40.0.%';

UPDATE RDNS
SET DOMAIN='NC Biolabs (frontiernet.net)'
where IP like '50.55.%'
or IP LIKE '50.45.%';

UPDATE RDNS
SET DOMAIN='moxnetworks (nantworks.com)'
where IP like '185.130.23%';

UPDATE RDNS
SET DOMAIN='Scripps Research Institute (scipps.edu)'
where IP like '192.26.252.%';

UPDATE RDNS
SET DOMAIN='Cornell University (cornell.edu)'
where IP like '132.236.%' or IP like '128.84.%';

UPDATE RDNS
SET DOMAIN='University of British Columbia (bc.net)'
where IP like '142.103.%';

UPDATE RDNS
SET DOMAIN='University of Alabama at Birmingham (uab.edu)'
where IP like '164.111.%';

UPDATE RDNS
SET DOMAIN='University of Sheffield (sheffield.ac.uk)'
where IP like '143.167.%';

UPDATE RDNS
SET DOMAIN='Tsinghua University (net.edu.cn)'
where IP like '58.206.%'
OR IP LIKE '166.111.%'
OR IP LIKE '210.36.%'
OR IP LIKE '210.37.%'
OR IP LIKE '210.38.%'
OR IP LIKE '210.39.%'
OR IP LIKE '211.64.%'
OR IP LIKE '211.65.%'
OR IP LIKE '211.66.%'
OR IP LIKE '211.67.%'
OR IP LIKE '211.68.%'
OR IP LIKE '211.69.%'
OR IP LIKE '219.246.7%'
OR IP LIKE '222.196.%'
OR IP LIKE '222.197.%'
OR IP LIKE '222.198.%'
OR IP LIKE '200a:da:%'
;

UPDATE RDNS
SET DOMAIN='net.edu.cn (Huazhong University Of Science And Technology)'
WHERE IP like '211.67.3%';

UPDATE RDNS
SET DOMAIN = 'Wuhan Hua Zhong Augulture University'
WHERE IP LIKE '211.69.141.%';

UPDATE RDNS
SET DOMAIN='St. Jude Childrens Research Hospital (stjude.org)'
WHERE IP LIKE '192.55.208.%';

UPDATE RDNS
SET DOMAIN='Boston University (bu.edu)'
WHERE IP LIKE '192.12.187.%';

UPDATE RDNS
SET DOMAIN='Alibaba Cloud (alibaba.com)'
WHERE IP LIKE '47.25%'
OR IP LIKE '47.116.%'
OR IP LIKE '47.91.%'
OR IP LIKE '47.92.%'
OR IP LIKE '47.93.%'
OR IP LIKE '47.94.%'
OR IP LIKE '47.95.%'
OR IP LIKE '101.132.%'
OR IP LIKE '101.133.%'
OR IP LIKE '39.96.%'
OR IP LIKE '39.97.%'
OR IP LIKE '39.98.%'
OR IP LIKE '39.99.%'
OR IP LIKE '39.100.%'
OR IP LIKE '39.101.%'
OR IP LIKE '39.102.%'
OR IP LIKE '39.103.%'
OR IP LIKE '39.104.%'
OR IP LIKE '39.105.%'
OR IP LIKE '39.106.%'
OR IP LIKE '39.107.%'
OR IP LIKE '39.108.%'
;

UPDATE RDNS
SET DOMAIN='KU Leuven (kuleuven.be)'
WHERE IP LIKE '134.58.%';

UPDATE RDNS
SET DOMAIN='University of Hamburg (uni-hamburg.de)'
WHERE IP LIKE '134.100.%';

UPDATE RDNS
SET DOMAIN='Helmholtz Centre for Environmental Research (ufz.de)'
WHERE IP LIKE '141.65.%';

UPDATE RDNS
SET DOMAIN='Friedrich-Loeffler-Institut (fli.de)'
where IP LIKE '193.22.11%'
or IP LIKE '2001:638%';

UPDATE RDNS
SET DOMAIN='Edinburgh University (ed.ac.uk)'
WHERE
IP LIKE '192.41.103%' OR
IP LIKE '192.41.104%' OR
IP LIKE '192.41.105%' OR
IP LIKE '192.41.11%' OR
IP LIKE '192.41.12%' OR
IP LIKE '192.41.131.%';

UPDATE RDNS
SET DOMAIN = 'net.edu.cn (Zhejiang University)'
WHERE IP LIKE '222.205.%';

UPDATE RDNS
SET DOMAIN=
'a-star.edu.sg (Singapore Agency For Science, Technology And Research)'
WHERE IP LIKE '103.37.196%';

UPDATE RDNS
SET DOMAIN='net.edu.cn (Shandong Agricultural University)'
WHERE IP LIKE '202.194.13%';

UPDATE RDNS
SET DOMAIN='ucsf.edu (University of California San Francisco)'
WHERE IP LIKE '169.230.%';

UPDATE RDNS
SET DOMAIN='shmtu.edu.cn (Shanghai Maritime University)'
WHERE IP LIKE '58.246.161.1%';

UPDATE RDNS
SET DOMAIN='tu-dresden.de (Dresden University of Technology)'
WHERE IP LIKE '141.30.%';

UPDATE RDNS
SET DOMAIN='memphis.edu'
WHERE IP LIKE '141.22%';

UPDATE RDNS
SET DOMAIN='rr.com (Charter Communications)'
WHERE IP LIKE '76.8%' OR
IP LIKE '76.9%' OR
IP LIKE '68.172.%' OR
IP LIKE '2603:80%' OR
IP LIKE '2603:60%' OR
IP LIKE '2600:6C%'
;

UPDATE RDNS
SET DOMAIN='kumc.edu (University of Kansas Medical Center)'
WHERE IP LIKE '169.147.%';

UPDATE RDNS
SET DOMAIN='ksu.edu (Kansas State University)'
where IP LIKE '129.130.%';

UPDATE RDNS
SET DOMAIN='lanl.gov (Los Alamos National Laboratory)'
WHERE IP LIKE '192.12.184.%' OR IP LIKE '128.165.%';

UPDATE RDNS
SET DOMAIN='cnnic.cn (Beijing Zhongbangyatong Telecom Technology)'
WHERE IP LIKE '124.207.%';

UPDATE RDNS
SET DOMAIN='uohyd.ac.in (University of Hyderabad)'
WHERE IP LIKE '14.139.69.%';

UPDATE RDNS
SET DOMAIN='nebraska.edu (University of Nebraska-Lincoln)'
WHERE IP LIKE '129.93.%';

UPDATE RDNS
SET DOMAIN='lrz.ed (Leibniz Supercomputing Center)'
WHERE IP LIKE '129.187.%';

UPDATE RDNS
SET DOMAIN='ucla.edu'
where IP LIKE '164.67.%'
or IP LIKE '192.154.2.%';

UPDATE RDNS
SET DOMAIN='rochester.edu (University of Rochester)'
WHERE IP LIKE '128.151.%';

UPDATE RDNS
SET DOMAIN='oath.com (Yahoo/Oath Holdings)'
WHERE IP LIKE '68.180.2%';

UPDATE RDNS
SET DOMAIN='au.dk (Aarhus University)'
WHERE IP LIKE '130.225.3%';

UPDATE RDNS
SET DOMAIN='virginia.edu (University of Virginia)'
WHERE IP LIKE '128.143.%';

UPDATE RDNS
SET DOMAIN='anu.edu.au (Australian National University)'
WHERE IP LIKE '203.0.19.%' or IP LIKE '130.56.%';

UPDATE RDNS
SET DOMAIN='ethz.ch (Swiss Federal Institute of Technology Zurich)'
WHERE IP LIKE '82.130.8%'
or IP LIKE '130.60.%';

UPDATE RDNS
SET DOMAIN='init7.net (Switzerland Init Seven AG)'
WHERE IP LIKE '81.6.39.%';

UPDATE RDNS
SET DOMAIN='partners.org (Massachusetts General Hospital)'
WHERE IP LIKE '132.183.%';

UPDATE RDNS
SET DOMAIN='merck.com (Merck and Co)'
WHERE IP LIKE '54.4%';

UPDATE RDNS
SET DOMAIN='ucr.edu (University of California Riverside)'
WHERE IP LIKE '138.23.%';

UPDATE RDNS
SET DOMAIN='ipriver.net'
where
IP LIKE '5.157.64.%' or
IP LIKE '5.157.65.%' or
IP LIKE '5.157.66.%' or
IP LIKE '5.157.67.%' or
IP LIKE '5.157.68.%' or
IP LIKE '5.157.69.%' or
IP LIKE '5.157.70.%' or
IP LIKE '5.157.71.%';

UPDATE RDNS
SET DOMAIN='houstonmethodist.org (The Methodist Hospital)'
where IP LIKE '206.83.48.%'
OR IP LIKE '206.83.5%';

UPDATE RDNS
SET DOMAIN='oist.jp (Okinawa Institute of Science and Technology)'
where IP LIKE '203.181.243.%';

UPDATE RDNS
SET DOMAIN='moffitt.org (H. Lee Moffitt Cancer Center & Research Institute, Inc)'
where IP LIKE '206.81.15$' or ip like '206.81.16%';

UPDATE RDNS
set DOMAIN='en.sbu.ac.ir (Shahid Beheshti University)'
where ip like '94.184.11%';

UPDATE RDNS
set domain='uni-freiburg.edu (University of Freiburg)'
where IP like '132.230.%';

UPDATE RDNS
set domain='shanxitele.com (Shanxi Telecom)'
where ip like '123.174.%';

update rdns
set domain='hinet.net (Chunghwa Telecom)'
where ip like '122.118.%';

update rdns
set domain='turkcell.com.tr (Turkcell Tellcom)'
where
ip like '176.232.%' or
ip like '176.233.%' or
ip like '176.234.%' or
ip like '176.235.%' or
ip like '176.236.%';

UPDATE RDNS
set domain='sharcnet.ca (University of Waterloo)'
where ip like '199.241.16%';

UPDATE RDNS
set domain='ucdenver.edu (University of Colorado)'
where ip like '140.226.%';

update rdns
set domain='iu.edu (Indiana University)'
where ip like '149.165.%';

update rdns
set domain='ku.edu (University of Kansas)'
where ip like '129.237.%';

update rdns
set domain='att.com (AT&T)'
where ip like '2600:1700:%'
or ip like '104.176.%'
or ip like '104.177.%'
or ip like '104.178.%'
or ip like '104.179.%'
or ip like '104.180.%'
or ip like '104.181.%'
or ip like '104.182.%'
or ip like '104.183.%'
or ip like '104.184.%'
or ip like '104.185.%'
or ip like '104.186.%'
or ip like '104.187.%'
or ip like '104.188.%'
or ip like '104.189.%'
or ip like '104.190.%'
or ip like '104.191.%'
or ip like '2600:170%';

update rdns
set domain='nih.go.jp (Japan National Institute of Infectious Diseases)'
where ip like '202.241.%';

update rdns
set domain='cam.ac.uk (University of Cambridge)'
where ip like '131.111.%';

update rdns
set domain='nyp.org (New York Presbyterian Hospital)'
where ip like '156.145.%';

update rdns
set domain='umn.edu (University of Minnesota)'
where ip like '128.101.%' or ip like '131.212.%' or ip like '134.84.%' or ip like '146.57.%' or ip like '160.94.%' or ip like '192.35.86.%' or ip like '192.154.%';

update rdns
set domain='buffalo.edu (SUNY Buffalo)'
where ip like '128.205.%';

update rdns
set domain='hudsonalpha.org (HIB-12)'
where ip like '52.119.%';

update rdns
set domain='kbn.com.hk (Hong Kong Broadband)'
where ip like '61.238.%';

update rdns
set domain='psligthwave.com (Family Tree DNA)'
where ip like '66.249.108.%';

update rdns
set domain='rice.edu (Rice University)'
where ip like '128.42.%';

update rdns
set domain='dtu.dk (Danmarks Tekniske Universitet)'
where ip like '192.38.%';

update rdns
set domain='fda.gov (U.S. Food & Drug Administration)'
where ip like '150.148.%';

update rdns
set domain='rci.rogers.com (Roger Communications Canada)'
where ip like '72.138.%';

update rdns
set domain='cernet.edu.cn (Zhejiang University)'
where ip like '210.32.%'
or ip like '219.222.%'
or ip like '219.223.%'
or ip like '222.192.%'
or ip like '2001:da8%'
or ip like '2001:250:%'
;

update rdns
set domain='roche.com (Genentech Inc)'
where ip like '72.34.1%' or ip like '128.137.%';

-- softlayer.com
update rdns
set domain='ibm.com (IBM Cloud)'
where ip like '158.85.%';

update rdns
set domain='jnj.com (Johnson & Johnson)'
where ip like '148.177.%';

update rdns
set domain='cmu.edu (Carnegie Mellon)'
where ip like '128.2.%';

update rdns
set domain='mssm.edu (Mount Sinai School of Medicine)'
where ip like '146.203.%';

update rdns
set domain='meduniwien.ac.at (Medical University of Vienna)'
where ip like '193.171.1%';

update rdns
set domain='partners.org (Brigham & Womens Hospital)'
where ip like '170.223.%';

update rdns
set domain='stanford.edu (Stanford University)'
where
ip like '171.64.%' or
ip like '171.65.%' or
ip like '171.66.%' or
ip like '171.67.%';

update rdns
set domain='kaist.ac.kr (Korea Advanced Institute of Science and Technology)'
where ip like '143.248.%';

update rdns
set domain='Bredband2.se (Bredband2 i Skandinavien AB)'
where ip like '31.208.100.%';

update rdns
set domain='wanadoo.fr (France Telecom/Orange)'
where ip like '86.247.9%' or ip like '86.247.10%'
or ip like '80.52.%';

update rdns
set domain='nat.moe (Nato Research Ltd)'
where ip like '134.195.101.%';

update rdns
set domain='utk.edu (Universift of Tennessee Knoxville)'
where ip like '192.249.%';

update rdns
set domain='warwick.ac.uk (University of Warwick)'
where ip like '137.205.%';

update rdns
set domain='Vodafone NRW GmbH (unitymedia.de)'
where ip like '92.50.%'
or ip like '2402:81%'
or ip like '2402:3a80%';

update rdns
set domain='Centurylink (lumen.com)'
where ip like '75.16%'
or ip like '75.17%';

update rdns
set domain='Memorial Sloan-Kettering Cancer Center (mskcc.org)'
where ip like '140.163.%';

update rdns
set domain='Educational and research network for Luxembourg (restena.lu)'
where ip like '158.64.%';

update rdns
set domain='University of Melbourne (unimelb.edu.au)'
where ip like '128.250.252.%';

update rdns
set domain='Science Park Watergraafsmeer (surfsara.nl)'
where ip like '145.100.20%';

update rdns
set domain='ZhangPan Corp Yancheng (yc.js.cn)'
where ip like '221.231.5.%';

update rdns
set domain='Mastertel Network For Wargaming (mastertel.ru)'
where ip like '195.133.216.%';

update rdns
set domain='City of Hope Medical Center (cityofhope.org)'
where ip like '128.137.%';

update rdns
set domain='University of Wyoming (uwyo.edu)'
where ip like '129.72.%';

update rdns
set domain='Hurricane Electric (he.net)'
where ip like '2001:470%';

update rdns
set domain='Telefonica de Espana (telefonica.es)' where
ip like '80.36.%' or
ip like '80.37.%' or
ip like '80.38.%' or
ip like '80.39.%';

update rdns
set domain='Jackson Laboratory (jax.org)'
where
ip like '64.147.48.%' or
ip like '64.147.49.%' or
ip like '64.147.50.%' or
ip like '64.147.51.%' or
ip like '64.147.52.%' or
ip like '64.147.53.%' or
ip like '64.147.54.%' or
ip like '64.147.55.%' or
ip like '64.147.56.%' or
ip like '64.147.57.%' or
ip like '64.147.58.%' or
ip like '64.147.59.%' or
ip like '64.147.60.%' or
ip like '64.147.61.%' or
ip like '64.147.62.%' or
ip like '64.147.63.%';

update rdns
set domain='Mayo Clinic (mayo.edu)'
where ip like '129.176.%';

update rdns
set domain='PiKNiK & Company Inc (congentco.com)'
where ip like '38.70.%';

update rdns
set domain='DigitalOcean (digitalocean.com)'
where
IP LIKE '192.241.%' OR
IP LIKE '144.86.173.%' OR
IP LIKE '162.243.%';

update rdns
set domain='Juelich Supercomputing Centre (fz-juelich.de)'
where ip like '134.94.%';

update rdns
set domain='Speedium.nl (speedium.nl)'
where ip like '212.6.53.%';

update rdns
set domain='Zap-Sib TransTeleCom (zsttk.ru)'
where ip like '109.171.%';

update rdns
set domain='RWTH Aachen University (rwth-aachen.de)'
where ip like '134.61.%';

update rdns
set domain='Flinders University (flinders.edu.au)'
where ip like '129.96.%';

update rdns
set domain='cloudflare.com (Cloudflare Inc.)'
where
ip like '104.16.%'  or
ip like '104.17.%'  or
ip like '104.18.%'  or
ip like '104.19.%'  or
ip like '104.20.%'  or
ip like '104.21.%'  or
ip like '104.22.%'  or
ip like '104.23.%'  or
ip like '104.24.%'  or
ip like '104.25.%'  or
ip like '104.26.%'  or
ip like '104.27.%'  or
ip like '104.28.%'  or
ip like '104.29.%'  or
ip like '104.30.%'  or
ip like '104.31.%'  or
ip like '2a09:ba%'
;

update rdns
set domain='University of Baltimore (ubalt.edu)'
where ip like '198.202.5.%' ;

update rdns
set domain='zscaler.com (ZScaler Inc.)'
where ip like '136.226.%' or IP like '165.225.%' ;

update rdns
set domain='Palo Alto Networks (paloaltonetworks.com)'
where
ip like '147.185.132.%' or
ip like '147.185.133.%' or
ip like '147.185.134.%' or
ip like '147.185.135.%' or
ip like '147.185.136.%' or
ip like '147.185.137.%' or
ip like '147.185.138.%' or
ip like '147.185.139.%'
 ;

update rdns
set domain='Yandex (yandex.ru)'
where ip like '213.180.203.%';

update rdns
set domain='Juelich Supercomputing Centre (fz-juelich.de)'
where ip like '134.94.%';

update rdns
set domain='cogentco.com'
where ip like '38.%';

update rdns
set domain='hetzner.com (Hetzner Online GmbH)'
where ip like '188.40.%';

update rdns
set domain='University of North Carolina at Charlotte (charlotte.edu)'
where ip like '152.15.%';

update rdns
set domain='Dana-Farber Cancer Institute (dana-farber.org)'
where ip like '155.52.%';

update rdns
set domain='Vanderbilt University (vanderbilt.edu)'
where ip like '129.59.%';

update rdns
set domain='Merit Networks (merit.edu)'
where ip like '198.1%';

update rdns
set domain='TOT-NET (totisp.net)'
where ip like '113.53.%';

update rdns
set domain='Vietnam Posts and Telecommunications Group (vnpt.vn)'
where ip like '200e:ee0%'
or ip like '2001:ee%'
or ip like '14.160.%'
or ip like '14.161.%'
or ip like '14.162.%'
or ip like '14.163.%'
or ip like '14.164.%'
or ip like '14.165.%'
or ip like '14.166.%'
or ip like '14.167.%'
or ip like '14.168.%'
or ip like '14.169.%'
or ip like '14.169.%'
or ip like '14.170.%'
or ip like '14.171.%'
or ip like '14.172.%'
or ip like '14.173.%'
or ip like '14.174.%'
or ip like '14.175.%'
or ip like '14.176.%'
or ip like '14.177.%'
or ip like '14.178.%'
or ip like '14.179.%'
or ip like '14.179.%'
or ip like '14.180.%'
or ip like '14.181.%'
or ip like '14.182.%'
or ip like '14.183.%'
or ip like '14.184.%'
or ip like '14.185.%'
or ip like '14.186.%'
or ip like '14.187.%'
or ip like '14.188.%'
or ip like '14.189.%'
or ip like '14.190.%'
or ip like '14.191.%'
or ip like '14.224.%'
or ip like '14.225.%'
or ip like '14.226.%'
or ip like '14.227.%'
or ip like '14.228.%'
or ip like '14.229.%'
or ip like '14.230.%'
or ip like '14.231.%'
or ip like '14.232.%'
or ip like '14.233.%'
or ip like '14.234.%'
or ip like '14.235.%'
or ip like '14.236.%'
or ip like '14.237.%'
or ip like '14.238.%'
or ip like '14.239.%'
or ip like '14.240.%'
or ip like '14.241.%'
or ip like '14.242.%'
or ip like '14.243.%'
or ip like '14.244.%'
or ip like '14.245.%'
or ip like '14.246.%'
or ip like '14.247.%'
or ip like '14.248.%'
or ip like '14.249.%'
or ip like '14.250.%'
or ip like '14.251.%'
or ip like '14.252.%'
or ip like '14.253.%'
or ip like '14.254.%'
or ip like '14.225.%' ;

update rdns
set domain='Bharti Airtel Office (airtel.com)'
where ip like '2401:4900:%' or ip like '106.192.%';

update rdns
set domain='Saudi Telecom (stc.com.sa)'
where ip like '2001:16a%';

update rdns
set domain='Zain Group (sz.zain.com)'
where ip like '2a02:cb80:4%';

update rdns
set domain='Oracle Corpoartion (oracle.com)'
where
ip like '129.144.%' or
ip like '129.145.%' or
ip like '129.146.%' or
ip like '129.147.%' or
ip like '129.148.%' or
ip like '129.149.%' or
ip like '129.150.%' or
ip like '129.151.%' or
ip like '129.152.%' or
ip like '129.153.%' or
ip like '129.154.%' or
ip like '129.155.%' or
ip like '129.156.%' or
ip like '129.157.%' or
ip like '129.158.%' or
ip like '129.159.%' ;

update rdns
set domain='Argonne National Laboratory (anl.gov)'
where  ip like '140.221.%';

update rdns
set domain='Reliance Jio Infocomm Limited (ril.com)'
where ip like '2409:4000'
or ip like '2405:20%'
or ip like '152.56.%'
or ip like '152.57.%'
or ip like '152.58.%'
or ip like '152.59.%' ;

update rdns
set domain='Sky Broadband (sky.uk)'
where ip like '2a02:%';

update rdns
set domain='Claro NXT Telecomunicacoes Ltda (virtua.com.br)'
where ip like '2804:%';

update rdns
set domain='Universidade Federal do Rio Grande do Sul (cpd.ufrgs.br)'
where ip like '2804:%';

update rdns
set domain='RVA TELECOM LTDA (jmnetwork.solutions)'
where ip like '2804:1004:%';

update rdns
set domain='Telefonica BR (telefonica.com)'
where ip like '2804:7f0:%' or ip like '2804:1b2%';

update rdns
set domain='Plancie Net Telecom Eireli (cert.br)'
where ip like '2804:7f00:%';

update rdns
set domain='Desempenho Provedor de Internet (performanceinfo.com.br)'
where ip like '2804:14c0%';

update rdns
set domain='British Telcom (bt.com)'
where ip like '2a00:23%';

update rdns
set domain='Universidad de Alicante (ua.es)'
where ip like '193.154.%' or ip like '193.145.%';

update rdns
set domain='Niigatga University (niigata-u.ac.jp)'
where ip like '133.25.%';

update rdns
set domain='Philippine Long Distance Telephone Co. (pltd.net)'
where ip like '2004:4450%';

update rdns
set domain='Virgin Media Consumer Broadband UK (virginmedia.com)'
where
ip like '82.28.88.%'
or ip like '82.28.89.%'
or ip like '82.28.90.%'
or ip like '82.28.91.%';

update rdns
set domain='National Research Center, Kurchatov Institute (kiae.ru)'
where ip like '144.206.%';

update rdns
set domain='Wellcome Trust Sanger Institute (jisc.ac.uk)'
where ip like '193.62.2%';

update rdns
set domain='NTT America (ntt.net)'
where ip like '198.66.%';

update rdns
set domain='Telefonica de Argentina (tmoviles.com.ar)'
where ip like '186.132.%';

update rdns
set domain='Maroc Telecom'
where ip like '41.141.%' or ip like '105.157.%';

update rdns
set domain='Airtek (airtek.com.ve)'
where ip like '38.171.%';

update rdns
set domain='Latin American and Caribbean IP address Regional Registry (lacnic.net)'
where ip like '167.62.%';

update rdns
set domain='Administracion Nacional de Telecomunicaciones (antel.net.uy)'
where ip like '186.52.%';

update rdns
set domain='SpaceX Services Inc (spacex.com)'
where ip like '98.97.%';

update rdns
set domain='Nexton Technologies (nexeontech.com)'
where
ip like '96.9.192.%' or
ip like '96.9.193.%' or
ip like '96.9.194.%' or
ip like '96.9.195.%' or
ip like '96.9.196.%' or
ip like '96.9.197.%' or
ip like '96.9.198.%' or
ip like '96.9.199.%' or
ip like '96.9.200.%' or
ip like '96.9.201.%' or
ip like '96.9.202.%' or
ip like '96.9.203.%' or
ip like '96.9.204.%' or
ip like '96.9.205.%' or
ip like '96.9.206.%' or
ip like '96.9.207.%' or
ip like '96.9.209.%' or
ip like '96.9.209.%' or
ip like '96.9.210.%';

update rdns
set domain='MB Eisina (Lithunia)'
where ip like '2a13:dc%';

update rdns
set domain='Correos Telecom (correos.com)'
where ip like '158.172.%';

update rdns
set domain='Seedbox (rapidseedbox.com)'
where ip like '2a10:%' or ip like '2a13:f40%';

update rdns
set domain='Telekom Malaysia Berhad (tm.com.my)'
where ip like '2001:e68%';



UPDATE RDNS
SET DOMAIN = 'googleusercontent.com (GCP)'
WHERE DOMAIN = 'bc.googleusercontent.com (GCP)'
  OR DOMAIN = 'bc.googleusercontent.com';

UPDATE RDNS
SET DOMAIN='microsoft.com (Azure Cloud)'
where ip like '2603:1%' or ip like '2a01:111%' or ip like '2620:1ec%' or ip like '2602:f%'
or ip like '4.128.%'
or ip like '4.129.%'
or ip like '4.130.%'
or ip like '4.131.%'
or ip like '4.132.%'
or ip like '4.133.%'
or ip like '4.134.%'
or ip like '4.135.%'
or ip like '4.136.%'
or ip like '4.137.%'
or ip like '4.139.%'
or ip like '4.140.%'
or ip like '4.141.%'
or ip like '4.142.%'
or ip like '4.143.%'
or ip like '4.144.%'
or ip like '4.145.%'
or ip like '4.146.%'
or ip like '4.147.%'
or ip like '4.148.%'
or ip like '4.149.%'
or ip like '4.15%'
or ip like '4.16%'
or ip like '4.17%'
or ip like '4.18%'
or ip like '4.19%'
or ip like '4.20%'
or ip like '4.21%'
or ip like '4.22%'
or ip like '4.23%'
or ip like '4.24%'
or ip like '4.25%'
;

UPDATE RDNS
SET DOMAIN='amazon.com (AWS Amazon)'
where ip like '2a05:d0%';

UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - Known Virus Team (GCP)'
WHERE IP = '35.231.190.137';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - Novel Virus Team (GCP)'
WHERE IP = '34.73.156.113';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - Novel Virus Team (GCP)'
WHERE IP = '35.231.230.192';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - Novel Virus Team (GCP)'
WHERE IP = '35.243.208.79';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - Novel Virus Team (GCP)'
WHERE IP = '34.73.133.228';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - Novel Virus Team (GCP)'
WHERE IP = '34.73.180.208';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - Project Testing Team (GCP)'
WHERE IP = '34.73.135.146';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - Computational Scaling and Indexing Team (GCP)'
WHERE IP IN ('35.237.148.23',
             '35.196.81.205');


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - Machine Learning Team (GCP)'
WHERE IP = '35.245.82.131';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - aa-rnaseq-clustering'
WHERE IP = '35.196.70.3';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - aa-rnaseq-metadata'
WHERE IP = '35.190.160.141';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - aa-rnaseq-splice-variant'
WHERE IP = '35.196.107.66';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - aa-rnaseq-sre-and-var'
WHERE IP = '35.196.72.10';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - aa-rnaseq-visualization'
WHERE IP = '35.196.10.168';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - aa-rnaseq-test'
WHERE IP = '35.212.2.36';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - aa-rnaseq-gan-gpu'
WHERE IP = '35.196.150.8';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - aa-pangenome-data-upload'
WHERE IP = '35.235.88.60';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - aa-pangenome-data-upload'
WHERE IP = '35.227.101.5';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - vkt-mongodb02'
WHERE IP = '33.245.126.160';


UPDATE RDNS
SET DOMAIN = 'Codeathon (codeathon.nih.gov)  - vkt-mongodb02'
WHERE IP = '35.245.126.160';

update RDNS
SET DOMAIN = 'googleusercontent.com (GCP) (nih.gov)'
where IP in (
'34.83.135.126',
'35.186.177.152',
'35.230.169.204',
'35.230.183.178',
'35.237.94.203',
'35.245.18.255',
'35.245.189.18',
'35.245.245.236',
'35.245.83.107'
);

update RDNS
SET DOMAIN = 'NCBI Cloud (list.nlm.nih.gov)'
where IP in (
    '10.50.0.101', '10.50.120.37', '10.50.120.38', '10.50.120.39', '10.50.120.41', '10.50.120.42', '10.50.120.43', '10.50.120.45', '10.50.120.46', '10.50.120.47', '10.50.120.48', '10.50.120.54', '10.50.120.57', '10.50.120.58', '10.50.120.60', '10.50.120.61', '10.50.120.90', '10.50.3.94', '10.65.8.12', '10.65.8.16', '10.65.8.17', '10.65.8.18', '10.65.8.23', '10.65.8.29', '10.65.8.3', '10.65.8.37', '10.65.8.4', '10.65.8.42', '10.65.8.43', '10.65.8.49', '10.65.8.51', '10.65.8.52', '10.65.8.60', '10.65.8.65', '10.65.8.66', '10.65.8.70', '10.65.8.9', '10.70.120.12', '10.70.120.14', '10.70.120.16', '10.70.120.18', '10.70.120.19', '10.70.120.22', '10.70.120.27', '10.70.120.29', '10.70.120.74', '10.70.120.77', '10.70.120.79', '10.70.120.90', '10.70.126.101', '10.70.126.11', '10.70.126.12', '10.70.126.13', '10.70.126.14', '10.70.126.6', '10.70.127.129', '10.70.2.199', '10.70.2.240', '10.70.2.41', '10.70.2.83', '10.70.5.53' ,
 '100.26.180.208', '100.26.196.198', '18.204.1.217', '18.207.243.246', '18.207.254.142',
 '18.232.181.196', '18.232.51.233', '3.215.183.229', '3.227.211.222', '3.227.3.154',
 '3.229.142.101', '3.231.228.17', '3.234.210.11', '3.234.244.120', '3.235.148.55',
 '3.83.185.177', '34.204.204.179', '34.236.190.95', '34.239.162.127', '34.239.162.155',
 '34.239.168.37', '34.86.124.154', '34.86.27.235', '34.86.94.122', '35.170.73.177',
 '35.170.75.224', '35.170.76.139', '35.172.100.79', '35.172.121.21', '35.172.223.65',
 '35.173.35.220', '35.174.60.54', '35.175.120.124', '35.175.136.62', '35.175.201.205',
 '35.186.177.30', '35.186.178.40', '35.186.182.213', '35.186.182.226', '35.186.190.145',
 '35.188.230.133', '35.194.65.228', '35.194.77.116', '35.194.93.180', '35.199.32.82',
 '35.199.37.11', '35.199.38.117', '35.199.58.46', '35.199.59.195', '35.221.16.109',
 '35.221.38.227', '35.221.48.58', '35.221.51.21', '35.221.6.207', '35.230.164.30',
 '35.230.168.165', '35.230.172.170', '35.236.196.41', '35.236.200.245', '35.236.201.104',
 '35.236.201.50', '35.236.213.211', '35.236.218.173', '35.236.230.181', '35.236.231.58',
 '35.245.11.48', '35.245.117.192', '35.245.127.204', '35.245.135.215', '35.245.139.88',
 '35.245.140.87', '35.245.162.47', '35.245.168.193', '35.245.177.170', '35.245.179.96',
 '35.245.195.239', '35.245.197.200', '35.245.197.76', '35.245.201.45', '35.245.204.76',
 '35.245.217.213', '35.245.218.83', '35.245.221.45', '35.245.225.20', '35.245.231.141',
 '35.245.232.255', '35.245.237.180', '35.245.27.212', '35.245.29.234', '35.245.42.2',
 '35.245.45.168', '35.245.46.109', '35.245.50.229', '35.245.54.75', '35.245.57.231',
 '35.245.62.67', '35.245.63.74', '35.245.77.7', '35.245.87.54', '35.245.95.245',
 '18.207.224.226', '3.233.226.247', '34.204.176.41', '18.232.73.84', '3.234.243.33',
 '18.207.240.101', '18.207.135.85', '3.233.219.116',
 '34.200.252.124', '35.188.243.156', '35.236.229.250', '35.245.77.223',
 '34.226.204.124',
 '35.172.18.176',
 '104.196.216.152',
 '35.173.203.167',
 '35.221.3.33', '34.86.254.11', '35.245.149.51', '34.86.152.95', '35.236.206.30',
'3.235.229.68', '3.215.190.1', '44.192.48.128', '34.229.119.117', '44.200.64.42',
'3.214.224.20', '44.192.48.128', '3.237.10.148', '44.197.198.131',
'34.86.149.202', '35.199.4.74',
'3.235.246.35', '34.236.37.231', '44.192.81.182', '3.238.50.204', '44.192.54.107',
'34.145.176.141', '35.245.167.208',
'34.85.237.116', '35.236.230.198', '44.200.103.44', '3.236.218.131',

'3.215.23.195', '3.227.252.175', '3.236.64.217', '3.237.17.101', '34.145.160.100',
'34.148.181.26', '34.148.200.164', '34.148.218.163', '34.23.127.238', '34.23.84.253',
'34.75.252.72', '34.85.237.116', '35.229.23.201', '35.236.230.198', '35.237.104.220',
'35.237.15.65', '44.192.75.30', '44.200.103.44', '44.213.72.162'
);


select 'finished updates', datetime();

select count(*) as bad_recs from rdns where length(ip) < 7 or length(domain) < 6;
delete from rdns where length(ip) < 7 or length(domain) < 6;

select domain, count(*) as cnt from rdns group by domain order by cnt desc limit 20;

select substr(ip,0,8) as unknown_sub, count(*)
from rdns
where domain='Unknown'
group by unknown_sub
order by count(*) desc
limit 10;

select substr(ip,0,12) as unknown_sub, count(*)
from rdns
where domain='Unknown'
group by unknown_sub
order by count(*) desc
limit 10;

.timer off
.print "Preparing rdns_jsonl"
drop table if exists rdns_jsonl;
.timer once
create table rdns_jsonl as select json(json_object('ip',ip,'domain',domain)) as line from rdns;
.schema

.print "outputting..."
.headers off
.mode list
.output /tmp/rdns.jsonl
select * from rdns_jsonl;

.output
--.width 120 120
.print "hints"
--.print "gcloud config set account 253716305623-compute@developer.gserviceaccount.com"
--.print "export CLOUDSDK_CORE_PROJECT=ncbi-logmon"
--.print "gsutil cp /tmp/rdns.jsonl gs://logmon_cfg/rdns.jsonl"
.print "gcloud storage cp /tmp/rdns.jsonl gs://logmon_cfg/rdns.jsonl"
.print "bq rm -f strides_analytics.rdns"
.print "bq load --source_format=NEWLINE_DELIMITED_JSON --autodetect strides_analytics.rdns gs://logmon_cfg/rdns.jsonl"

--select ip,domain from rdns;
--select json(json_object('ip',ip,'domain',domain)) from rdns;
--select distinct json(json_object('ip',ip,'domain',domain)) from rdns order by ip;

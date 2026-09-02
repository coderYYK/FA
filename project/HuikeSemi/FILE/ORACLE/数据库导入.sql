-- 创建表空间
CREATE TEMPORARY TABLESPACE "TS_REGISTRY_TMP" TEMPFILE 
'/u01/app/oracle/oradata/ORCL/TS_REGISTRY_TMP.dbf' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_MYCIM" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_MYCIM.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_MYCIM_DAT" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_MYCIM_DAT.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_MYCIM_HIST" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_MYCIM_HIST.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_MYCIM_HIST_IDX" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_MYCIM_HIST_IDX.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_MYCIM_IDX" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_MYCIM_IDX.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_MYCIM_UNIT" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_MYCIM_UNIT.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_MYCIM_UNIT_IDX" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_MYCIM_UNIT_IDX.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_MYCIM_WORKFLOW" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_MYCIM_WORKFLOW.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_MYCIM_WORKFLOW_IDX" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_MYCIM_WORKFLOW_IDX.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_REGISTRY_DAT" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_REGISTRY_DAT.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_REGISTRY_IDX" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_REGISTRY_IDX.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "PAR_TBS01" DATAFILE 
'/u01/app/oracle/oradata/ORCL/PAR_TBS01.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "PAR_TBS02" DATAFILE 
'/u01/app/oracle/oradata/ORCL/PAR_TBS02.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "PAR_TBS03" DATAFILE 
'/u01/app/oracle/oradata/ORCL/PAR_TBS03.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "PAR_IDX01" DATAFILE 
'/u01/app/oracle/oradata/ORCL/PAR_IDX01.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "PAR_IDX02" DATAFILE 
'/u01/app/oracle/oradata/ORCL/PAR_IDX02.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "PAR_IDX03" DATAFILE 
'/u01/app/oracle/oradata/ORCL/PAR_IDX03.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "T2_DDMP" DATAFILE 
'/u01/app/oracle/oradata/ORCL/T2_DDMP.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TEMPORARY TABLESPACE "SPC_TEMP" TEMPFILE 
'/u01/app/oracle/oradata/ORCL/spc_temp.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_SPC" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_SPC.DBF' 
size 200m autoextend on next 200m maxsize unlimited;


CREATE TABLESPACE "TS_SPC_XXL" DATAFILE 
'/u01/app/oracle/oradata/ORCL/TS_SPC_XXL.DBF' 
size 200m autoextend on next 200m maxsize unlimited;




CREATE USER mycim_prod IDENTIFIED BY mycim_prod
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP;
-- Grant/Revoke role privileges
grant connect to mycim_prod;
grant dba to mycim_prod;
-- Grant/Revoke system privileges
grant unlimited tablespace to mycim_prod;


CREATE OR REPLACE DIRECTORY dump_dir AS '/home/oracle/DUMP';
impdp mycim_prod/mycim_prod@orcl directory=dump_dir REMAP_SCHEMA=mycim_prod:mycim_prod dumpfile=HKCDB.dmp logfile=HKCDB.log

impdp MYCIM/MYCIM@orcl directory=dump_dir REMAP_SCHEMA=MYCIM:MYCIM dumpfile=20250306XDEMO.DUMP logfile=20250306XDEMO.log
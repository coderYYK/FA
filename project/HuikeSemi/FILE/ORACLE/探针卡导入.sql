create table XXXXXX0927
(
  probe_inv_id         VARCHAR2(32),
  prob_id         VARCHAR2(32),
  probe_inv_rrn   NUMBER(8),
  probe_rrn   NUMBER(8)
);

SELECT * FROM XXXXXX0927 FOR UPDATE;
COMMIT;

--校验
CREATE TABLE XXXXXX092701 AS
SELECT * FROM XXXXXX0927 X WHERE NOT EXISTS (SELECT * FROM PROBE_INV P WHERE X.PROBE_INV_ID = P.PROBE_INV_ID);

DROP TABLE XXXXXX0927 PURGE;

UPDATE XXXXXX092701 X SET X.PROBE_RRN = (SELECT P.PROBE_RRN FROM PROBE P WHERE P.PROBE_ID = X.PROB_ID);
COMMIT;

INSERT INTO PROBE_INV
  (probe_rrn,
   probe_inv_rrn,
   probe_inv_id,
   receipt_date,
   status,
   eqpt_rrn,
   eqpt_id,
   up_to_eqpt_time,
   down_to_eqpt_time,
   usage_times,
   prev_eqpt_rrn,
   prev_eqpt_id,
   current_used_times,
   probe_td_times,
   warn_percent,
   max_percent,
   product_rrn,
   process_type,
   pincard_status,
   available_products,
   available_machines,
   qtime,
   site,
   produceer,
   notes,
   number_pms_completed,
   current_td_times,
   total_td_times,
   upper_pm_frequency,
   scrap_td_times)
  SELECT P.PROBE_RRN probe_rrn,
         OBJECT_SEQ.NEXTVAL probe_inv_rrn,
         X.PROBE_INV_ID,
         SYSDATE,
         'WAITING' status,
         NULL,
         NULL,
         NULL,
         NULL,
         NULL,
         NULL,
         NULL,
         NULL,
         P.PROBE_TD_TIMES,
         P.WARN_PERCENT,
         P.MAX_PERCENT,
         NULL,
         P.PROCESS_TYPE,
         NULL,
         NULL,
         NULL,
         NULL,
         P.SITE,
         NULL,
         '1',
         NULL,
         NULL,
         P.PROBE_TD_TIMES,
         P.UPPER_PM_FREQUENCY,
         P.SCRAP_TD_TIMES
    FROM XXXXXX092701 X
    LEFT JOIN PROBE P
      ON X.PROB_ID = P.PROBE_ID;
      
COMMIT;

UPDATE XXXXXX092701 X SET X.PROBE_INV_RRN = (SELECT P.PROBE_INV_RRN FROM PROBE_INV P WHERE P.PROBE_INV_ID = X.PROBE_INV_ID);
COMMIT;

INSERT INTO RELATION R
  (R.LINK_TYPE,
   R.FROM_RRN,
   R.TO_RRN,
   R.SEQUENCE_NUMBER,
   R.LAST_UPDATED_TIME,
   R.LAST_UPDATED_USER)
  SELECT 'PROBE_INV_TO_PRODUCT' LINK_TYPE,
         X.PROBE_INV_RRN FROM_RRN,
         E.TO_RRN,
         row_number() over(partition by X.PROBE_INV_RRN order by X.PROBE_INV_RRN) SEQUENCE_NUMBER,
         SYSDATE,
         200
    FROM XXXXXX092701 X, RELATION E
   WHERE X.PROBE_RRN = E.FROM_RRN
     AND E.LINK_TYPE = 'PROBE_TO_PRODUCT';

COMMIT;





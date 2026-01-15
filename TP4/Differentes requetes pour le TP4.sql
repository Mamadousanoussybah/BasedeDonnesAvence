/* =========================================================
   1.1 Sélectivité petite : col2 = 1
========================================================= */

-- Config A : FULL SCAN
SELECT /*+ FULL(T1) */ COUNT(*)
FROM T1
WHERE col2 = 1;

-- Config B : Index secondaire sur col2
DROP INDEX IDX_T1_C2_LOW;

CREATE INDEX IDX_T1_C2_LOW ON T1(col2);
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T1', cascade => TRUE);
END;
/

SELECT /*+ INDEX(T1 IDX_T1_C2_LOW) */ COUNT(*)
FROM T1
WHERE col2 = 1;

-- Config C : HASH CLUSTER sur col2 + indice HASH
DROP TABLE T1_HASH_C2;
DROP CLUSTER CL_HASH_T1_C2;

CREATE CLUSTER CL_HASH_T1_C2 (col2 trigger) HASHKEYS 256;

CREATE TABLE T1_HASH_C2
CLUSTER CL_HASH_T1_C2(col2)
AS SELECT * FROM T1;

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T1_HASH_C2', cascade => TRUE);
END;
/

SELECT /*+ HASH(T1_HASH_C2) */ COUNT(*)
FROM T1_HASH_C2
WHERE col2 = 1;


/* =========================================================
   1.2 Sélectivité grande : col3 = 1
========================================================= */

-- Config A : FULL SCAN
SELECT /*+ FULL(T1) */ COUNT(*)
FROM T1
WHERE col3 = 1;

-- Config B : Index secondaire sur col3 (IMPORTANT : on garde le hint demandé)
-- (On recrée l'index IDX_T1_C2_LOW mais il pointe ici sur col3)
DROP INDEX IDX_T1_C2_LOW;

CREATE INDEX IDX_T1_C2_LOW ON T1(col3);
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T1', cascade => TRUE);
END;
/

SELECT /*+ INDEX(T1 IDX_T1_C2_LOW) */ COUNT(*)
FROM T1
WHERE col3 = 1;

-- Config C : HASH CLUSTER sur col3 + indice HASH
-- (Noms distincts pour éviter le conflit cluster/table)
DROP TABLE T1_HASH_C2;
DROP CLUSTER CL_HASH_T1_C2;

CREATE CLUSTER CL_HASH_T1_C2 (col3 trigger) HASHKEYS 8;

CREATE TABLE T1_HASH_C2
CLUSTER CL_HASH_T1_C2(col3)
AS SELECT * FROM T1;

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T1_HASH_C2', cascade => TRUE);
END;
/

SELECT /*+ HASH(T1_HASH_C2) */ COUNT(*)
FROM T1_HASH_C2
WHERE col3 = 1;

-- Config D : BITMAP INDEX sur col3
DROP INDEX BM_T1_C3_HIGHSEL;

CREATE BITMAP INDEX BM_T1_C3_HIGHSEL ON T1(col3);

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T1', cascade => TRUE);
END;
/

SELECT /*+ INDEX(T1 BM_T1_C3_HIGHSEL) */ COUNT(*)
FROM T1
WHERE col3 = 1;


/* =========================================================
   2.1 Jointure simple : T1.col1 = T2.col1
========================================================= */

-- Config A : FULL SCAN
SELECT /*+ FULL(T1) FULL(T2) */ COUNT(*)
FROM T1, T2
WHERE T1.col1 = T2.col1;

-- Config B : Index + USE_HASH
DROP INDEX IDX_T1_C1_JOIN;
DROP INDEX IDX_T2_C1_JOIN;

CREATE INDEX IDX_T1_C1_JOIN ON T1(col1);
CREATE INDEX IDX_T2_C1_JOIN ON T2(col1);

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T1', cascade => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T2', cascade => TRUE);
END;
/

SELECT /*+ USE_HASH(T1 T2) */ COUNT(*)
FROM T1, T2
WHERE T1.col1 = T2.col1;

-- Config C : HASH CLUSTER hétérogène (T1 + T2, clé col1) sans indice
DROP TABLE T1_HASH_JOIN;
DROP TABLE T2_HASH_JOIN;
DROP CLUSTER CL_HASH_JOIN_C1;

CREATE CLUSTER CL_HASH_JOIN_C1 (col1 trigger) HASHKEYS 32768;

CREATE TABLE T1_HASH_JOIN
CLUSTER CL_HASH_JOIN_C1(col1)
AS SELECT * FROM T1;

CREATE TABLE T2_HASH_JOIN
CLUSTER CL_HASH_JOIN_C1(col1)
AS SELECT * FROM T2;

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T1_HASH_JOIN', cascade => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T2_HASH_JOIN', cascade => TRUE);
END;
/

SELECT COUNT(*)
FROM T1_HASH_JOIN, T2_HASH_JOIN
WHERE T1_HASH_JOIN.col1 = T2_HASH_JOIN.col1;

-- Config D : INDEX CLUSTER homogènes (un cluster par table) sans indice (dans la requête)
DROP TABLE T1_ICL;
DROP TABLE T2_ICL;
DROP INDEX IDX_CL_T1_JOIN;
DROP INDEX IDX_CL_T2_JOIN;
DROP CLUSTER CL_T1_C1_JOIN;
DROP CLUSTER CL_T2_C1_JOIN;

CREATE CLUSTER CL_T1_C1_JOIN (col1 trigger);
CREATE INDEX IDX_CL_T1_JOIN ON CLUSTER CL_T1_C1_JOIN;
CREATE TABLE T1_ICL CLUSTER CL_T1_C1_JOIN(col1) AS SELECT * FROM T1;

CREATE CLUSTER CL_T2_C1_JOIN (col1 trigger);
CREATE INDEX IDX_CL_T2_JOIN ON CLUSTER CL_T2_C1_JOIN;
CREATE TABLE T2_ICL CLUSTER CL_T2_C1_JOIN(col1) AS SELECT * FROM T2;

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T1_ICL', cascade => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T2_ICL', cascade => TRUE);
END;
/

SELECT COUNT(*)
FROM T1_ICL, T2_ICL
WHERE T1_ICL.col1 = T2_ICL.col1;


/* =========================================================
   2.2 Jointure double + sélection
========================================================= */

DROP INDEX IDX_T1_C2_SEL;
DROP INDEX IDX_T1_C1_SEL;
DROP INDEX IDX_T2_C1_SEL;
DROP INDEX IDX_T3_C11_SEL;
DROP INDEX IDX_T3_C12_SEL;

CREATE INDEX IDX_T1_C2_SEL ON T1(col2);
CREATE INDEX IDX_T1_C1_SEL ON T1(col1);
CREATE INDEX IDX_T2_C1_SEL ON T2(col1);
CREATE INDEX IDX_T3_C11_SEL ON T3(col11);
CREATE INDEX IDX_T3_C12_SEL ON T3(col12);

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T1', cascade => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T2', cascade => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'T3', cascade => TRUE);
END;
/

-- Requête optimisée (hint corrigé)
SELECT /*+ INDEX(T1 IDX_T1_C2_SEL)
          USE_HASH(T1 T3)
          USE_HASH(T2 T3) */ COUNT(*)
FROM T1, T2, T3
WHERE T1.col1 = T3.col11
  AND T2.col1 = T3.col12
  AND T1.col2 = 1;

-- Tests ORDERED
SELECT /*+ ORDERED INDEX(T1 IDX_T1_C2_SEL) */ COUNT(*)
FROM T1, T3, T2
WHERE T1.col1 = T3.col11
  AND T2.col1 = T3.col12
  AND T1.col2 = 1;

SELECT /*+ ORDERED INDEX(T1 IDX_T1_C2_SEL) */ COUNT(*)
FROM T3, T1, T2
WHERE T1.col1 = T3.col11
  AND T2.col1 = T3.col12
  AND T1.col2 = 1;

SELECT /*+ ORDERED INDEX(T1 IDX_T1_C2_SEL) */ COUNT(*)
FROM T2, T3, T1
WHERE T1.col1 = T3.col11
  AND T2.col1 = T3.col12
  AND T1.col2 = 1;

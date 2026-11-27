SET application_name = 'Task10_Session_2';
SET lock_timeout = 0;


/*
LOST UPDATE

Labour for Job 13 is 0.30 T1 tries to make it 0.40
and T2 also reads 0.30 and makes it 0.35 and commits and T1 resumes
and makes it 0.40 anyway losing T2 update
*/

BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT labour
FROM service_job
WHERE job_id = 13;

UPDATE service_job
SET labour = 0.35
WHERE job_id = 13;

COMMIT;

/*
INCONSISTENT ANALYSIS

P1 pre update and P12 post update values are mixed up */

BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT price AS product_1_price
FROM supplier_product
WHERE supplier_id = 2 AND product_id = 1;
-- 0.14

SELECT price AS product_2_price
FROM supplier_product
WHERE supplier_id = 2 AND product_id = 2;
-- 0.18

SELECT price AS product_12_price
FROM supplier_product
WHERE supplier_id = 2 AND product_id = 12;
--0.15

SELECT 0.14::NUMERIC + 0.18::NUMERIC + 0.15::NUMERIC
    AS inconsistent_observed_total;
--0.47
-- now this might look hardcoded but it can happen in a scenario
-- where real application runs separate queries milliseconds apart
-- while another transaction commits in split second

COMMIT;


/*
DIRTY-READ

this is pretty much impossible in postgres because dbms does not allow that
regardless this is one attempt
 */

BEGIN ISOLATION LEVEL READ UNCOMMITTED;

SHOW transaction_isolation;

SELECT price
FROM supplier_product
WHERE supplier_id = 2 AND product_id = 1;
-- 0.14, NOT 0.99.

COMMIT;


/*
NON-REPEATABLE READ SUBSTITUTE

Basically reading the same value inside the same transaction returns different values because
another concurrent transaction has already modified in the meantime.
*/

BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT price
FROM supplier_product
WHERE supplier_id = 2 AND product_id = 1;
-- 0.14

SELECT price
FROM supplier_product
WHERE supplier_id = 2 AND product_id = 1;
--0.16

COMMIT;


/*  REPEATABLE READ SERIALIZATION FAILURE
Basically when snapshot values dont match the latest committed ones
dbms prevents touching newer version of values
*/

BEGIN ISOLATION LEVEL REPEATABLE READ;

SELECT price
FROM supplier_product
WHERE supplier_id = 2 AND product_id = 1;

UPDATE supplier_product
SET price = price + 0.02
WHERE supplier_id = 2 AND product_id = 1;
-- SQL state: 40001

ROLLBACK;


/*
DEADLOCK
*/

BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT job_id
FROM service_job
WHERE job_id = 14
FOR UPDATE;

SELECT job_id
FROM service_job
WHERE job_id = 13
FOR UPDATE;

-- ERROR:  deadlock detected
-- Process 48291 waits for ShareLock on transaction 848; blocked by process 44938.
-- Process 44938 waits for ShareLock on transaction 849; blocked by process 48291. 

-- SQL state: 40P01
-- Detail: Process 48291 waits for ShareLock on transaction 848; blocked by process 44938.
-- Process 44938 waits for ShareLock on transaction 849; blocked by process 48291.
-- Hint: See server log for query details.
-- Context: while locking tuple (0,38) in relation "service_job"

ROLLBACK

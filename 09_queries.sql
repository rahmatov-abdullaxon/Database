BEGIN;

WITH valid_links AS (
    SELECT
        customer_id,
        property_id,
        ROW_NUMBER() OVER (ORDER BY customer_id, property_id) AS rn,
        COUNT(*) OVER () AS total_links
    FROM customer_property
),

gen_jobs AS (
    SELECT
        gs AS n,
        ((gs - 1) % (SELECT MAX(total_links) FROM valid_links)) + 1 AS target_rn
    FROM GENERATE_SERIES(1, 12000) AS gs
)

INSERT INTO service_job (customer_id, property_id, booking_date, status, labour, materials, discount)
SELECT
    vl.customer_id,
    vl.property_id,
    DATE '2025-01-01' + ((gj.n % 700))::INT,
    CASE (gj.n % 3)
        WHEN 0 THEN 'Completed'
        WHEN 1 THEN 'Underway'
        ELSE 'Booked'
    END,
    ROUND((50 + (gj.n % 450))::NUMERIC, 2),
    ROUND((10 + (gj.n % 120))::NUMERIC, 2),
    ROUND((gj.n % 25)::NUMERIC, 2)
FROM gen_jobs gj
JOIN valid_links vl ON vl.rn = gj.target_rn;

WITH target_jobs AS (
    SELECT
        job_id,
        booking_date
    FROM service_job
    ORDER BY job_id DESC
    LIMIT 11000
)

INSERT INTO service_visit (job_id, visit_number, start_time, finish_time)
SELECT
    tj.job_id,
    v.visit_num,
    tj.booking_date::TIMESTAMP + (v.visit_num || ' days')::INTERVAL + INTERVAL '08:00:00',
    tj.booking_date::TIMESTAMP + (v.visit_num || ' days')::INTERVAL + INTERVAL '08:00:00'
    + (((tj.job_id + v.visit_num) % 4 + 1) || ' hours')::INTERVAL
FROM target_jobs tj
CROSS JOIN GENERATE_SERIES(1, 5) AS v (visit_num)
ON CONFLICT (job_id, visit_number) DO NOTHING;

COMMIT;

ANALYZE;

SELECT
    'service_job',
    COUNT(*)
FROM service_job
UNION ALL
SELECT
    'service_visit',
    COUNT(*)
FROM service_visit;


-- Business Question: Which commercial customers with completed jobs booked in
-- 2026 had visits lasting longer than three hours, and how many such visits
-- did each complete?
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    c.customer_id,
    c.name,
    c.business_name,
    COUNT(*) AS long_visit_count,
    ROUND(SUM(sj.total), 2) AS combined_job_value
FROM customer c
JOIN service_job sj
    ON sj.customer_id = c.customer_id
JOIN service_visit sv
    ON sv.job_id = sj.job_id
WHERE c.is_commercial = TRUE
  AND sj.status = 'Completed'
  AND sj.booking_date >= DATE '2026-01-01'
  AND (sv.finish_time - sv.start_time) > INTERVAL '3 hours'
GROUP BY
    c.customer_id,
    c.name,
    c.business_name
ORDER BY
    long_visit_count DESC;


-- Failed Attempt
CREATE INDEX idx_fail_service_job_status ON service_job (status);
ANALYZE service_job;

EXPLAIN (ANALYZE, BUFFERS)
SELECT
    c.customer_id,
    c.name,
    c.business_name,
    COUNT(*) AS long_visit_count,
    ROUND(SUM(sj.total), 2) AS combined_job_value
FROM customer c
JOIN service_job sj
    ON sj.customer_id = c.customer_id
JOIN service_visit sv
    ON sv.job_id = sj.job_id
WHERE c.is_commercial = TRUE
  AND sj.status = 'Completed'
  AND sj.booking_date >= DATE '2026-01-01'
  AND (sv.finish_time - sv.start_time) > INTERVAL '3 hours'
GROUP BY
    c.customer_id,
    c.name,
    c.business_name
ORDER BY
    long_visit_count DESC;

DROP INDEX idx_fail_service_job_status;

-- Successful attempt
CREATE INDEX idx_opt_service_job_completed_2026
    ON service_job (booking_date, customer_id)
    WHERE status = 'Completed';

CREATE INDEX idx_opt_service_visit_long_duration
    ON service_visit (job_id)
    WHERE (finish_time - start_time) > INTERVAL '3 hours';

ANALYZE service_job;
ANALYZE service_visit;

EXPLAIN (ANALYZE, BUFFERS)
SELECT
    c.customer_id,
    c.name,
    c.business_name,
    COUNT(*) AS long_visit_count,
    ROUND(SUM(sj.total), 2) AS combined_job_value
FROM customer c
JOIN service_job sj
    ON sj.customer_id = c.customer_id
JOIN service_visit sv
    ON sv.job_id = sj.job_id
WHERE c.is_commercial = TRUE
  AND sj.status = 'Completed'
  AND sj.booking_date >= DATE '2026-01-01'
  AND (sv.finish_time - sv.start_time) > INTERVAL '3 hours'
GROUP BY
    c.customer_id,
    c.name,
    c.business_name
ORDER BY
    long_visit_count DESC;




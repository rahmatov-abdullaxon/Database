BEGIN;

CREATE SCHEMA audit;

CREATE TABLE audit.audit_log (
    log_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    changed_by TEXT NOT NULL DEFAULT SESSION_USER,
    table_name TEXT NOT NULL,
    operation TEXT NOT NULL
);

CREATE FUNCTION audit.log_change() RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS
$$
BEGIN
    INSERT INTO audit.audit_log (table_name, operation)
    VALUES (TG_TABLE_NAME, TG_OP);
    RETURN NULL;
END;
$$;

CREATE TRIGGER tr_audit_payment AFTER INSERT OR UPDATE OR DELETE ON payment FOR EACH STATEMENT EXECUTE FUNCTION audit.log_change();
CREATE TRIGGER tr_audit_invoice AFTER INSERT OR UPDATE OR DELETE ON invoice FOR EACH STATEMENT EXECUTE FUNCTION audit.log_change();
CREATE TRIGGER tr_audit_customer AFTER INSERT OR UPDATE OR DELETE ON customer FOR EACH STATEMENT EXECUTE FUNCTION audit.log_change();
CREATE TRIGGER tr_audit_service_job AFTER INSERT OR UPDATE OR DELETE ON service_job FOR EACH STATEMENT EXECUTE FUNCTION audit.log_change();

CREATE SCHEMA reporting;

CREATE VIEW reporting.monthly_revenue AS
SELECT
    DATE_TRUNC('month', booking_date)::DATE AS month,
    COUNT(*) AS total_jobs,
    SUM(total) AS total_revenue
FROM service_job
GROUP BY month;

CREATE VIEW reporting.product_consumption AS
SELECT
    cp.product_type,
    cp.name AS product,
    SUM(u.quantity) AS total_quantity
FROM product_usage AS u
INNER JOIN cleaning_product AS cp ON u.product_id = cp.product_id
GROUP BY cp.product_type, cp.name;

--    By default PUBLIC grants any new user rights to CONNECT, USAGE, EXECUTE.
--    This goes out the window in the principle of least privilage
--    so I revoked all of them.
REVOKE ALL ON DATABASE coursework FROM public;
REVOKE ALL ON SCHEMA public FROM public;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public, audit FROM public;

CREATE ROLE role_reporting NOLOGIN;
CREATE ROLE role_importer NOLOGIN;
CREATE ROLE role_application NOLOGIN;
CREATE ROLE role_auditor NOLOGIN;

GRANT CONNECT ON DATABASE coursework TO role_reporting, role_importer, role_application, role_auditor;

GRANT USAGE ON SCHEMA reporting TO role_reporting;
GRANT SELECT ON reporting.monthly_revenue, reporting.product_consumption TO role_reporting;

GRANT USAGE ON SCHEMA public TO role_importer;
GRANT SELECT, INSERT, UPDATE ON cleaning_product, supplier, supplier_product, certification, machine TO role_importer;

GRANT USAGE ON SCHEMA public TO role_application;
GRANT SELECT, INSERT, UPDATE ON customer, customer_contact, property, customer_property,
service_job, product_usage, service_visit, operates, invoice TO role_application;
GRANT SELECT, INSERT ON payment TO role_application;
GRANT SELECT ON cleaning_product, machine TO role_application;
GRANT SELECT (employee_id, name) ON field_technician TO role_application;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO role_application;

GRANT USAGE ON SCHEMA audit TO role_auditor;
GRANT SELECT ON audit.audit_log TO role_auditor;


--column level level grant
GRANT USAGE ON SCHEMA public TO role_reporting;
GRANT SELECT (customer_id, name, is_residential, is_commercial) ON customer TO role_reporting;


-- view plus grant on the view
CREATE VIEW reporting.customer_directory AS
SELECT
    customer_id,
    name,
    is_residential,
    is_commercial
FROM public.customer;
GRANT SELECT ON reporting.customer_directory TO role_reporting;

--View-level grants are easier to maintain because 
--the database administrator defines a single stable interface (reporting.customer_directory), 
--whereas column-level grants require updating permissions across multiple roles 
--whenever new non-sensitive columns are added. Column-level grants still require USAGE on the public schema—
--allowing users to see the table's full column catalog (\d customer) and infer restricted values via WHERE 
--or error messages—whereas a view inside a separate reporting schema completely hides the underlying table 
--and restricted email column. If the base table changes (e.g., email is split or name is renamed), 
--a column-level grant breaks or leaves new columns inaccessible, while a view can use column aliases 
--to preserve backward compatibility without changing downstream permissions.


CREATE ROLE ali LOGIN PASSWORD '1980';
CREATE ROLE ahmad LOGIN PASSWORD '1990';
CREATE ROLE hamza LOGIN PASSWORD '2000';
CREATE ROLE ibrohim LOGIN PASSWORD 'mobile';
CREATE ROLE application LOGIN PASSWORD '1985';

-- ali can check the logs against financial figures if anything seems suspicious in the reports
GRANT role_auditor TO ali;
GRANT role_reporting TO ali;
GRANT role_auditor TO hamza;
GRANT role_reporting TO ahmad;
GRANT role_importer TO ibrohim;
GRANT role_application TO application;

COMMIT;


-- 1. role_reporting
SET ROLE role_reporting;
SELECT * FROM reporting.monthly_revenue;       -- SUCCEEDS
SELECT * FROM public.customer;                 -- REFUSED
-- ERROR:  permission denied for table customer 
--
-- SQL state: 42501
RESET ROLE;

-- 2. role_importer
SET ROLE role_importer;
SELECT * FROM cleaning_product;                -- SUCCEEDS
DELETE FROM cleaning_product
WHERE product_id = 1;                                  -- REFUSED
-- ERROR:  permission denied for table cleaning_product 
--
-- SQL state: 42501
RESET ROLE;

-- 3. role_application
SET ROLE role_application;
SELECT
    employee_id,
    name
FROM field_technician;                         -- SUCCEEDS
SELECT hire_date FROM field_technician;        -- REFUSED
-- ERROR:  permission denied for table field_technician 
--
-- SQL state: 42501
RESET ROLE;

-- 4. role_auditor
SET ROLE role_auditor;
SELECT * FROM audit.audit_log;                 -- SUCCEEDS
SELECT * FROM reporting.monthly_revenue;       -- REFUSED: permission denied for schema reporting
-- ERROR:  permission denied for schema reporting
-- LINE 3: SELECT * FROM reporting.monthly_revenue;       -- REFUSED: p...
--                       ^ 
--
-- SQL state: 42501
-- Character: 97
RESET ROLE;


-- demonstrating privilage propogation

CREATE ROLE rufus LOGIN PASSWORD 'foo';
CREATE ROLE dufus LOGIN PASSWORD 'bar';

GRANT CONNECT ON DATABASE coursework TO rufus, dufus;
GRANT USAGE ON SCHEMA public TO rufus, dufus;
GRANT SELECT ON certification TO rufus WITH GRANT OPTION;

SET ROLE rufus;
GRANT SELECT ON certification TO dufus;
RESET ROLE;

SET ROLE dufus;
SELECT * FROM certification;  --SUCCEEDS
RESET ROLE;

REVOKE SELECT ON certification FROM rufus;
-- ERROR:  dependent privileges exist
-- HINT:  Use CASCADE to revoke them too. 
--
-- SQL state: 2BP01
REVOKE SELECT ON certification FROM rufus CASCADE;

SET ROLE dufus;
SELECT * FROM certification;  --REFUSED
-- ERROR:  permission denied for table certification 
--
-- SQL state: 42501
RESET ROLE;

REVOKE ALL ON DATABASE coursework FROM rufus, dufus;
REVOKE ALL ON SCHEMA public FROM rufus, dufus;
DROP ROLE rufus;
DROP ROLE dufus;

--Segregation of duties is disseminating the privileges among independent entities. 
--This is done so no single user has unchecked control. This prevent misuse of of information.
-- In this database one person must never have both role_application and role_auditor.
-- role_application changes real money and job records (like invoice amounts and discounts),
-- while role_auditor checks the logs to catch suspicious changes.
-- If someone had both, they could lower a friend's bill and then check the logs to see if they got caught.
-- Keeping the doer separate from the checker makes sure nobody can police themselves.

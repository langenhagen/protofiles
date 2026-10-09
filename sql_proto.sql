----------------------------------------------------------------------------------------------------
-- comments :)

-- that's a single line comment

----------------------------------------------------------------------------------------------------
-- pitfalls

-- apparently, postgres wants single quotes; best use single quotes

----------------------------------------------------------------------------------------------------
-- meta administrative stuff

select sqlite_version();

\pset pager off  -- postgres disable pager, i.e. print all to stdout

\s  -- postgres show command history

SHOW wal_level  -- postgres, show setting

.headers on   -- sqlite, show headers
.mode column  -- sqlite, delimit columns by tabstops instead of pipes `|` ; might cut off long cell values


----------------------------------------------------------------------------------------------------
-- administrative stuff - groups and users

export PGPASSWORD=pass  # in bash; a way to set the PostgreSQL password via env variable

pg_dump --host='myhost' --port=5432 --username=postgres --dbname=mydb --table='mytable' --schema-only   > myschema.txt  # in bash, dump the schema of a table

CREATE GROUP my_group
SELECT groname FROM pg_group;  -- show groups

DROP GROUP my_group

CREATE USER my_user WITH PASSWORD 'test123' IN GROUP my_group
\du  -- in postgres, list users

REVOKE CONNECT ON DATABASE postgres FROM PUBLIC  -- disable group PUBLIC users access to database `postres`


----------------------------------------------------------------------------------------------------
-- show permissions

-- mysql for current user
SHOW GRANTS


----------------------------------------------------------------------------------------------------
-- show the running queries

show processlist

----------------------------------------------------------------------------------------------------
-- the interactive fundamentals

show databases  -- mysql
\list           -- in postgres show databases,
\l              -- in postgres, show databases
\l+             -- in postgres, show databases with extra info

use mydatabase  -- also important in sql scripts
\c              -- use database in postgres

show tables
\d             -- show things in postgres
\dt            -- show tables in postgres
.tables        -- show tables in sqlite

DESCRIBE mytable  -- show meta information about the table, columns and such
\d mytable        -- in postgres, describe the table
desc mytable  -- short form of describe mytable
.schema mytable -- sqlite similar to describe; shows how the table was created; don't add a semicolon to this command
pragma table_info(skill_iteration);  -- sqlite similar to describe; get info about table's columns


.indexes  -- list indexes in SQLite


----------------------------------------------------------------------------------------------------
-- database fundamentals

CREATE DATABASE mydb
DROP DATABASE mydb

----------------------------------------------------------------------------------------------------
-- types

bool        -- tinyint(1)
tinyint(1)  -- same as bool

----------------------------------------------------------------------------------------------------
-- table fundamentals

CREATE TABLE mytable (
    user_id serial PRIMARY KEY,
    username VARCHAR ( 50 ) UNIQUE NOT NULL,
    password VARCHAR ( 50 ) NOT NULL,
    email VARCHAR ( 255 ) UNIQUE NOT NULL,
    created_on TIMESTAMP NOT NULL,
    last_login TIMESTAMP
);

DROP TABLE mytable;

----------------------------------------------------------------------------------------------------
-- column types

varchar ( <n> ) -- variable length char of max length <n>
serial          -- autoincrement posgres
json            -- postgres
jsonb           -- posgre, better json type


CREATE TYPE my_type AS ENUM ('good', 'bad', 'yippie');  -- enum type in postgres


----------------------------------------------------------------------------------------------------
-- query data

SELECT * FROM mytable
SELECT mycol1, mycol3 FROM mytable
SELECT mytable.mycol1, mytable.mycol3 FROM mytable
SELECT mt.mycol1, mt.mycol3 FROM mytable mt

SELECT mycol1, mycol3 FROM mytable WHERE mycol2 = "some value"   -- where
SELECT * FROM mytable WHERE mycol2 = "some value" AND myothercol != 42  -- where with 2 conditions

SELECT * FROM mytable WHERE mycol LIKE "%jack%jones%"   -- match strings case insensitive

SELECT name, lastname from students WHERE name BETWEEN "A" AND "N"  -- check ranges with BETWEEN

select token, uuid from skills where token in ('andi','mandi','sugar','candy');


----------------------------------------------------------------------------------------------------
-- postgres query JSON
-- see: https://www.postgresql.org/docs/9.5/functions-json.html

SELECT mycol -> 'my_jsonkey' -> 'my_nested_json_key' ->> 69 FROM mytable;  -- postgres select a nested JSON array at index 69

SELECT mycol ->> 'myfield' FROM mytable;

SELECT * FROM mytable WHERE my_json_col->>'myfield' = 'foobar';

SELECT * FROM mytable WHERE (mycol -> 'myfield') is null;


----------------------------------------------------------------------------------------------------
-- count rows

SELECT COUNT(*) FROM mytable
SELECT COUNT(DISTINCT weekday) FROM birthdays   -- likely yields 7


----------------------------------------------------------------------------------------------------
-- group rows

SELECT mycol, COUNT(*) AS n FROM mytable GROUP BY mycol  -- one result row per distinct mycol
SELECT mycol, COUNT(*) AS n FROM mytable GROUP BY mycol ORDER BY n DESC


----------------------------------------------------------------------------------------------------
-- join tables

SELECT mt.mycol1, ot.othercol
FROM mytable mt
JOIN othertable ot ON ot.mytable_id = mt.id  -- keep only rows that have a match in both tables
WHERE ot.othercol IS NOT NULL                -- IS NOT NULL checks for missing values; != can't


----------------------------------------------------------------------------------------------------
-- get all distinct values in a column

SELECT DISTINCT mt.mycol FROM mytable mt WHERE mt.myothercol = "miau"


SELECT DISTINCT mt.mycol FROM mytable mt WHERE mt.myothercol = "miau" ORDER BY ASC

----------------------------------------------------------------------------------------------------
-- variables

SET @my_variable = "%jack%jones%";

SELECT * FROM my_brands abb WHERE brand LIKE @my_variable;


----------------------------------------------------------------------------------------------------
-- insertion of rows

INSERT INTO mytable (name) VALUES ("Arthur");
INSERT INTO mytable (name, type) VALUES ('MyName','g00d');
INSERT INTO mytable (name, type) VALUES ('MyName','g00d'),('OtherName','b4d');


-- long version with fields specified
INSERT INTO events (
    aggregate_id,
    timestamp,
    body
)
VALUES (
    '83f7fd3a-51fe-4ec0-80ca-ad4d3f2c0dcd',         -- apparently postgres wants single quotes ' '
    '2019-09-22T23:07:01',
    '{"this":"is", "my":2, "friend":{"jason":[1,2,3,5]}}'
)

-- short version
INSERT INTO events VALUES (
    '83f7fd3a-51fe-4ec0-80ca-ad4d3f2c0dcd',
    '2019-09-22T23:07:01',
    '{"this":"is", "my":3, "friend":{"jake":[6,7,8]}}'
)

INSERT INTO my_table SELECT * FROM other_table;  -- insert results from a select query


----------------------------------------------------------------------------------------------------
-- update rows

UPDATE mytable SET name = 'Damian', city = 'Berlin' WHERE customer_id = 666;

UPDATE alembic_version SET version_num = '448f011cf715';


----------------------------------------------------------------------------------------------------
-- deletion

DELETE FROM mytable                -- delete everything from mytable
DELETE FROM mytable mt WHERE mt.mycol = 'nooo'

----------------------------------------------------------------------------------------------------
-- alter table

ALTER TABLE mytable DROP COLUMN mycolumn;  -- doesn't work with asncient SQLite DBs.


ALTER TABLE mytable ADD COLUMN mycolumn VARCHAR(15);


ALTER TABLE mytable
    DROP COLUMN mycolumn,
    ADD COLUMN column_name VARCHAR(16);


-- rename a column in old MySQL
ALTER TABLE mytable
    CHANGE oldcolname newcolname varchar(20);


-- rename a column in common new SQL
ALTER TABLE mytable
    RENAME COLUMN oldcolname TO newcolname;


----------------------------------------------------------------------------------------------------
-- get the currnt time

select Now();  -- postgres



----------------------------------------------------------------------------------------------------
-- extensions

\dx -- show extensions in postrges
select * FROM pg_extension; -- show extension in postrges via sql code
select * FROM pg_available_extensions  -- show available extensions in postrges


create extension "uuid-ossp";
create extension if not exists "uuid-ossp";


----------------------------------------------------------------------------------------------------
-- complex transactions with BEGIN - COMMIT

BEGIN;
select id into temp table mytemptable from table1 where box_id=19 and token!='123456';
select id into temp table myothertemptable from table2 where skill_id in (select id from mytemptable);
delete from table1 where id in (select id from mytemptable);
delete from table3 where iteration_id in (select id from myothertemptable);
delete from table2 where skill_id in (select id from mytemptable);
COMMIT;


----------------------------------------------------------------------------------------------------
-- athena / trino - cte (common table expression) (WITH)
-- athena = aws (amazon web services) sql query service on files in s3 (simple storage service)
-- trino = the open source sql engine athena is built on

-- a cte names an intermediate result; reads top to bottom like a pipeline
WITH volume AS (
    SELECT account, count(*) AS requests
    FROM mydb.logs
    GROUP BY account
)
SELECT v.account, v.requests
FROM volume v
WHERE v.account NOT LIKE 'svc-%'                       -- exclude by prefix
  AND v.account NOT LIKE '%-e2e'                       -- exclude by suffix
  AND v.account NOT IN ('internal-a', 'internal-b')    -- exclude by name
  AND v.requests > 100000                              -- arbitrary threshold
ORDER BY v.requests DESC;


----------------------------------------------------------------------------------------------------
-- athena / trino - create table as select (CTAS) with iceberg

-- iceberg means atomic, row-editable tables.
-- without table_type = 'ICEBERG', athena makes a plain hive-style table:
-- the s3 folder is the table, with no file list and no row-level edits
CREATE TABLE mydb.mytable
WITH (                                 -- table properties; not a cte, despite the keyword WITH
    table_type = 'ICEBERG',
    format = 'PARQUET',                -- parquet = columnar file format
    location = 's3://my-bucket/mytable/',  -- must be an empty s3 prefix
    is_external = false
) AS  -- the table is filled with the select that follows
SELECT mycol1, mycol2 FROM mydb.othertable;


----------------------------------------------------------------------------------------------------
-- athena / trino - filtering on a date partition

-- a partition is a slice of the table stored in its own s3 folder, here one per day
-- always filter on the partition column (dt) with an exact value or a range,
-- otherwise athena scans (and bills) the whole table
-- dt (date) is a string partition column, so filter it with strings to prune partitions
select * from mydb.logs where logs.dt = '2026-01-31'
AND logs.query like '%some-token%'

-- relative: seven complete days ending yesterday; today's partition is incomplete
-- date_format(<date>, '%Y-%m-%d') turns a date into a string like '2026-01-31'
SELECT account, count(*) AS requests
FROM mydb.logs
WHERE dt >= date_format(current_date - interval '7' day, '%Y-%m-%d')
  AND dt <  date_format(current_date, '%Y-%m-%d')
GROUP BY account;


----------------------------------------------------------------------------------------------------
-- athena / trino - show partitions

SHOW PARTITIONS mydb.logs;  -- one row per partition, e.g. dt=2026-01-31; hive-style tables only

-- newest partitions first; handy to check whether today's data has landed yet
SHOW PARTITIONS mydb.logs ORDER BY dt DESC LIMIT 5;

-- iceberg tables have no SHOW PARTITIONS; query the hidden metadata table instead (note the quotes)
SELECT * FROM "mytable$partitions";


----------------------------------------------------------------------------------------------------
-- athena / trino - inspect tables and views

SHOW CREATE TABLE mydb.mytable;  -- the ddl (data definition language), incl. location and format

-- the sql behind a view
SELECT view_definition
FROM information_schema.views
WHERE table_schema = 'mydb'
  AND table_name = 'myview';


----------------------------------------------------------------------------------------------------
-- athena - join across catalogs (federated query)

-- <catalog>.<schema>.<table>; quote catalog names with special characters or capitals
-- the default catalog is "AwsDataCatalog"; a federated source (e.g. snowflake) has its own
SELECT v.account, v.requests, s.account_level
FROM (
    SELECT account, count(*) AS requests
    FROM "AwsDataCatalog".mydb.logs
    WHERE dt = '2026-01-31'
    GROUP BY account
) v
JOIN "Snowflake".myschema.accounts s
  ON s.account_id = v.account
WHERE s.account_level IS NOT NULL
  AND s.account_level <> ''                            -- empty string is not NULL
  AND s.account_level NOT IN ('demo', 'staff')
ORDER BY v.requests DESC

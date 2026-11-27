# DBS.CW1.23919

A database coursework project demonstrating end-to-end database design and implementation for a cleaning-services business using PostgreSQL, MongoDB and Valkey.

Copyright (C) 2026 Abdullaxon Rahmatov. Licensed under AGPL-3.0-only. See LICENSE.

## Requirements
- PostgreSQL 18.6
- MongoDB 8.3.9 (mongosh 2.14.3)
- Valkey 9.1.2

## Setup
Create a fresh PostgreSQL database named coursework. Execute 01_ddl.sql, then 02_insert.sql. Run the remaining PostgreSQL exercises as required. Execute 06_transactions_s1.sql and 06_transactions_s2.sql in separate sessions. Run 07_nosql_mongo.js with mongosh and 08_nosql_redis.txt with valkey-cli.

Warning: 01_ddl.sql, 04_teardown.sql, 07_nosql_mongo.js and 08_nosql_redis.txt contain destructive operations. Use disposable databases only. 05_security.sql contains demonstration passwords; never reuse them.

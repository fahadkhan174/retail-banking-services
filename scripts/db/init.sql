-- Runs once, as superuser `postgres`, when the data volume is empty. Dev only: every password is 'dev'.
SELECT format('CREATE ROLE %I LOGIN PASSWORD %L', s || r, 'dev')
FROM unnest(ARRAY['ledger','transfer','audit','notification','keycloak']) AS t(s),
     unnest(ARRAY['_owner','_app']) AS u(r)
\gexec

-- PUBLIC may not connect; the app role gets CONNECT back (the owner needs no grant).
SELECT unnest(ARRAY[
  format('CREATE DATABASE %I OWNER %I', s || '_db', s || '_owner'),
  format('REVOKE ALL ON DATABASE %I FROM PUBLIC', s || '_db'),
  format('GRANT CONNECT ON DATABASE %I TO %I', s || '_db', s || '_app')])
FROM unnest(ARRAY['ledger','transfer','audit','notification','keycloak']) AS t(s)
\gexec

-- No tables yet, so default privileges. Per database, hence one \connect each.
-- keycloak_db needs none: Keycloak (lesson 11) manages its own schema and logs in as its owner.
\connect ledger_db
ALTER DEFAULT PRIVILEGES FOR ROLE ledger_owner IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO ledger_app;
ALTER DEFAULT PRIVILEGES FOR ROLE ledger_owner IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO ledger_app;
\connect transfer_db
ALTER DEFAULT PRIVILEGES FOR ROLE transfer_owner IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO transfer_app;
ALTER DEFAULT PRIVILEGES FOR ROLE transfer_owner IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO transfer_app;
\connect audit_db
ALTER DEFAULT PRIVILEGES FOR ROLE audit_owner IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO audit_app;
ALTER DEFAULT PRIVILEGES FOR ROLE audit_owner IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO audit_app;
\connect notification_db
ALTER DEFAULT PRIVILEGES FOR ROLE notification_owner IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO notification_app;
ALTER DEFAULT PRIVILEGES FOR ROLE notification_owner IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO notification_app;

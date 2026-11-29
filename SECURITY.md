# Security
- Never commit credentials. The runner reads `SNOWFLAKE_*` environment variables only.
- Run the lab in a throwaway account or database. `05_privileges.sql` creates a role and grants it to your user;
  `99_cleanup.sql` removes it.
- Report vulnerabilities privately through GitHub Security Advisories, not public issues.

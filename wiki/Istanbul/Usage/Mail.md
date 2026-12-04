#host/istanbul #status/active #area/mail #usage
Mails are configured through [[Postfix]], [[Dovecot]] and [[RSpamd]]. To add a domain to the valid sending list, simply connect to the `mail` database in [[PostgreSQL]], and add said entry to the `domains` table:
```sql
INSERT INTO domains (name) VALUES ('example.neekokun.com');
```
to add a user, the `mailuser` bin is provided. Otherwise, insert an entry to the `users` table manually:
```sql
INSERT INTO users (localpart, domain, enabled) VALUES ('user', 'example.neekokun.com', true);
```

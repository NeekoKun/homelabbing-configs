#service/postfix #host/istanbul #status/active #area/mail
## Configuration
- Requires hashing function and cipher suites which pass [internet.nl](https://internet.nl)
- Forwards mail to dovecot for handling inboxes
- Follows the [[PostgreSQL]] database for domains, users and aliases

[^sources]`hosts/istanbul/mail/postfix.nix`
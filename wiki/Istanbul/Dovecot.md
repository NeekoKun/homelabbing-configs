#service/dovecot #host/istanbul #status/active #area/mail 
## Configuration
- Requires [[Istanbul/PostgreSQL]] for handling users
- Requires ACME for provisioning a mail.neekokun.com certificate pair for email retrival
	- Requires TLSv1.3
[^sources]`hosts/istanbul/mail/dovecot.nix`
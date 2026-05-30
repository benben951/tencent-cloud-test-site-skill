# Tencent Cloud Pitfalls

## Lessons from prior migration

- Official support for Express does not mean a migrated project is low risk.
- Always deploy a minimal probe before moving the real site.
- Avoid naming browser JS and server entry files the same, such as `app.js`.
- Check Node runtime version before using modern syntax.
- Verify environment variables in the deployed `/health` response.
- Deployment success is not the same as a public URL that works on mobile.
- Static assets must return correct MIME headers; otherwise browsers may download files.
- Clarify monthly cost and deletion path before creating cloud resources.

## Stop conditions

Stop retrying and re-evaluate if the same failure appears three times:

- Build image fails without clear logs.
- Static assets are downloaded.
- Public URL returns 503.
- Environment variables are missing.
- The platform routes to source code instead of serving the app.

---
name: tencent-cloud-test-site
description: Create and validate a minimal Tencent Cloud or CloudBase probe website before migrating real projects. Use when the user asks to deploy, test, configure, or troubleshoot a small Tencent Cloud website, CloudBase CloudRun service, SCF/CloudBase route, domestic-access test site, or wants a safe one-click cloud deployment probe before moving a production app.
---

# Tencent Cloud Test Site

## Core Rule

Do not create, deploy, or modify Tencent Cloud resources until the user explicitly confirms cost/billing risk for that action. It is safe to generate a local probe project and run local tests without confirmation.

## Workflow

1. Create a minimal probe site with `scripts/New-TencentProbeSite.ps1`.
2. Run local checks for `/`, `/health`, `/api/echo`, and static JS/CSS MIME behavior.
3. Package the probe site as a zip or folder for Tencent CloudBase CloudRun / Cloud Hosting.
4. Deploy only after the user confirms billing and target environment.
5. After deployment, test from PC and phone using the public URL.
6. Migrate the real project only if the probe passes.

## Quick Start

Run this from PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\jie13\.codex\skills\tencent-cloud-test-site\scripts\New-TencentProbeSite.ps1 `
  -OutputPath C:\Users\jie13\Desktop\tencent-cloud-probe-site `
  -RunLocalTest `
  -CreateZip
```

The script creates a small Express app with:

- `GET /`
- `GET /health`
- `GET /api/echo?msg=ok`
- static `public/style.css`
- static `public/client.js`
- `Dockerfile`
- `.dockerignore`
- deployment checklist

## Tencent Cloud Preference

Prefer CloudBase CloudRun / cloud container hosting for Node + Express apps. Avoid SCF-first migration for existing sites unless the user specifically needs functions, because SCF entry conventions and static asset behavior can create confusing failures.

## Required Probe Checks

Before moving any real project, verify:

- Homepage returns `200`.
- CSS and JS load with correct content type, not as downloads.
- `/health` returns JSON and shows expected environment variables.
- `/api/echo?msg=ok` returns JSON.
- Public URL opens on phone using mobile data.
- Console shows how to stop/delete the resource.
- Estimated monthly cost is understood.

## If Deployment Fails

Read `references/pitfalls.md` for known failure patterns. Do not keep retrying the real project. Fix the probe first or switch platform.

## References

- Use `references/cloudbase-deploy-playbook.md` when the user is ready to deploy to Tencent CloudBase.
- Use `references/pitfalls.md` when diagnosing Tencent Cloud / CloudBase deployment failures.
- Use `references/post-deploy-checks.md` after a public URL is available.

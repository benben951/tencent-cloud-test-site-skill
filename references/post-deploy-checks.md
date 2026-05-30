# Post Deploy Checks

Given a public URL, run these checks before migrating the real project.

```powershell
$base = "https://example.com"
Invoke-WebRequest "$base/" -UseBasicParsing | Select-Object StatusCode,Headers
Invoke-RestMethod "$base/health"
Invoke-RestMethod "$base/api/echo?msg=ok"
Invoke-WebRequest "$base/client.js" -UseBasicParsing | Select-Object StatusCode,Headers
```

Pass criteria:

- `/` returns 200.
- `/health` returns JSON with `ok: true`.
- `/api/echo` returns JSON with `ok: true`.
- `/client.js` returns a JavaScript content type and does not download unexpectedly.
- Phone opens the same URL on mobile data.

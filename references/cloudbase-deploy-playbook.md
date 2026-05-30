# CloudBase Deploy Playbook

Use this only after the user confirms Tencent Cloud billing risk and target environment.

## Preferred path

Use CloudBase CloudRun / cloud container hosting for an Express app.

## Minimum deployment inputs

- Tencent Cloud account is not in arrears.
- CloudBase environment exists.
- Region is selected.
- Billing model is understood.
- The generated probe site passed local tests.

## Console deployment outline

1. Open CloudBase console.
2. Select the target environment.
3. Open CloudRun / cloud container hosting.
4. Create a new service from local upload or repository.
5. Use the probe project folder or generated zip.
6. Set container port to `8080`.
7. Set start command to `npm start` if requested.
8. Add environment variable `SERVICE_NAME=tencent-cloud-probe-site`.
9. Deploy.
10. Copy the public URL and run post-deploy checks.

## Do not proceed if

- The console does not show pricing or resource stop/delete controls.
- The service wants to create unrelated paid resources.
- The probe static JS downloads instead of rendering as JavaScript.
- `/health` is not reachable.

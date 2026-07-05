# Deploying the web app to Google Cloud Run

This hosts the Flutter **web** build as a container on **Cloud Run** and gives you a
public HTTPS URL like `https://kural-thozhan-xxxxx-uc.a.run.app`. No local Docker
needed — Cloud Build builds the image in the cloud from the `Dockerfile` in this
folder.

Files that make this work (already in `app/`):
- `Dockerfile` — builds Flutter web, then serves it with nginx.
- `nginx.conf` — SPA routing + listens on Cloud Run's `$PORT`.
- `.dockerignore` / `.gcloudignore` — keep the upload/image small and secret-free.
- `deploy-web.sh` — one-command deploy wrapper.

---

## 1. One-time prerequisites

1. **A Google Cloud project with billing enabled.**
   - Create/choose a project at https://console.cloud.google.com/projectcreate and
     note its **Project ID** (e.g. `kural-thozhan-123456`).
   - Cloud Run has a free monthly tier; you still must have billing enabled on the
     project. A tiny app like this typically costs ~$0.
2. **Install the gcloud CLI** (https://cloud.google.com/sdk/docs/install), then:
   ```bash
   gcloud auth login
   ```
3. **Generate the web platform files** for the project (only needed once — creates the
   `web/` folder the build requires):
   ```bash
   cd app
   flutter create --platforms=web .
   ```

---

## 2. Deploy (the easy way)

From inside `app/`:
```bash
./deploy-web.sh YOUR_PROJECT_ID
```
That's it. The script sets the project, enables the APIs, runs
`gcloud run deploy --source .`, and prints the public URL at the end.

Optional args: `./deploy-web.sh YOUR_PROJECT_ID us-central1 kural-thozhan`
(project, region, service name).

---

## 3. Deploy (the manual way — same thing, step by step)

```bash
cd app

# a) point gcloud at your project
gcloud config set project YOUR_PROJECT_ID

# b) enable the services used (one time; safe to re-run)
gcloud services enable run.googleapis.com \
                       artifactregistry.googleapis.com \
                       cloudbuild.googleapis.com

# c) build + deploy. --source . tells Cloud Build to build the Dockerfile,
#    push the image to Artifact Registry, and roll it out to Cloud Run.
gcloud run deploy kural-thozhan \
  --source . \
  --region us-central1 \
  --platform managed \
  --allow-unauthenticated \
  --port 8080
```

The first deploy asks a couple of confirmations (e.g. to create the
`cloud-run-source-deploy` Artifact Registry repo) — answer yes. When it finishes it
prints a **Service URL** — that's your public link. Open it in a browser.

Get the URL again any time:
```bash
gcloud run services describe kural-thozhan \
  --region us-central1 --format='value(status.url)'
```

Notes:
- `--allow-unauthenticated` makes it publicly reachable (a normal website). Remove it
  if you ever want it locked behind Google sign-in.
- Region: `us-central1` is a good default; pick one near your users if you prefer.

---

## 4. Shipping updates

Just run the deploy again — Cloud Run creates a new revision and shifts traffic to it
with zero downtime:
```bash
./deploy-web.sh YOUR_PROJECT_ID
```

---

## 5. Cost & scaling notes

- Cloud Run **scales to zero** — when nobody's visiting, you're not paying for compute.
- The free tier covers a large amount of requests/CPU each month; a personal app of
  this size is usually free or a few cents.
- Want to cap spend? Limit instances:
  ```bash
  gcloud run services update kural-thozhan --region us-central1 --max-instances 3
  ```

---

## 6. Add a custom domain later (optional)

When you're ready to move off the `*.run.app` URL:
```bash
gcloud beta run domain-mappings create \
  --service kural-thozhan --region us-central1 --domain app.yourdomain.com
```
It returns DNS records to add at your domain registrar; Google provisions the SSL
certificate automatically once DNS resolves.

---

## 7. Troubleshooting

- **"flutter build web" fails in the container / no `web/` folder** → you skipped
  step 1.3; run `flutter create --platforms=web .` and redeploy.
- **Build can't find `build/web`** → make sure you didn't add `web/` to `.gcloudignore`
  or `.dockerignore`; only `build/` (the output dir) should be ignored.
- **403 / "Forbidden" on the URL** → you deployed without `--allow-unauthenticated`;
  re-run the deploy with that flag.
- **Watch build logs**: the deploy command streams them; full logs are in the Cloud
  Build history in the Google Cloud console.
- **`PERMISSION_DENIED: The caller does not have permission` during "Building
  Container"** → on new projects the Cloud Build build runs as the Compute Engine
  default service account, which starts without the role it needs. Grant it:
  ```bash
  PROJECT_ID=YOUR_PROJECT_ID
  PROJECT_NUMBER=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')
  COMPUTE_SA="${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"
  gcloud projects add-iam-policy-binding $PROJECT_ID \
    --member="serviceAccount:${COMPUTE_SA}" --role="roles/cloudbuild.builds.builder"
  gcloud projects add-iam-policy-binding $PROJECT_ID \
    --member="serviceAccount:${COMPUTE_SA}" --role="roles/run.admin"
  gcloud projects add-iam-policy-binding $PROJECT_ID \
    --member="serviceAccount:${COMPUTE_SA}" --role="roles/iam.serviceAccountUser"
  ```
  Then redeploy. If these grant commands themselves fail with PERMISSION_DENIED, your
  account isn't Owner on the project — fix that in the IAM console first.
- **App loads but shows "Could not load … asset" / assets return `403`** → the
  `assets/` directories were copied into the image without read/traverse bits for
  nginx's worker user. The Dockerfile fixes this with
  `RUN chmod -R a+rX /usr/share/nginx/html` after the `COPY`. A `403` (not `404`) on
  `/assets/assets/data/…` is the tell-tale sign. After redeploying, hard-refresh the
  browser (Cmd/Ctrl+Shift+R) to clear cached responses.
- **Inspect the exact build failure**:
  ```bash
  gcloud builds list --limit=1 --format='value(id)'
  gcloud builds log <BUILD_ID>
  ```

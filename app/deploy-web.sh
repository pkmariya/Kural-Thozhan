#!/usr/bin/env bash
# Deploy the Flutter web app to Google Cloud Run.
# Usage:  ./deploy-web.sh YOUR_GCP_PROJECT_ID [region] [service-name]
set -euo pipefail

PROJECT="${1:?Pass your GCP project id: ./deploy-web.sh PROJECT_ID [region] [service]}"
REGION="${2:-us-central1}"
SERVICE="${3:-kural-thozhan}"

echo "==> Project: $PROJECT   Region: $REGION   Service: $SERVICE"

gcloud config set project "$PROJECT"

echo "==> Enabling required APIs (safe to re-run)"
gcloud services enable run.googleapis.com \
                       artifactregistry.googleapis.com \
                       cloudbuild.googleapis.com

echo "==> Building & deploying to Cloud Run"
gcloud run deploy "$SERVICE" \
  --source . \
  --region "$REGION" \
  --platform managed \
  --allow-unauthenticated \
  --port 8080

echo "==> Done. Public URL:"
gcloud run services describe "$SERVICE" --region "$REGION" \
  --format='value(status.url)'

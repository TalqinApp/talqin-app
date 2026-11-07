#!/bin/bash
# build/web (tool/build_web.sh) to Cloudflare Pages, the project behind web.talqin.app (web-talqin-build unless
# PAGES_PROJECT says otherwise). Or copy build/web into the web.talqin.app.build repo and push: Pages deploys it. A Cloudflare API token with "Cloudflare Pages: Edit", in the environment:
#   read -s CLOUDFLARE_API_TOKEN && export CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID=<account id>
#   bash tool/deploy_web.sh
set -euo pipefail
cd "$(dirname "$0")/.."
: "${CLOUDFLARE_API_TOKEN:?read -s CLOUDFLARE_API_TOKEN && export CLOUDFLARE_API_TOKEN}"
: "${CLOUDFLARE_ACCOUNT_ID:?export CLOUDFLARE_ACCOUNT_ID=<the account id>}"
npx --yes wrangler@3 pages deploy build/web --project-name="${PAGES_PROJECT:-web-talqin-build}" --branch=main

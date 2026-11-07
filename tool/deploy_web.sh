#!/bin/bash
# build/web (tool/build_web.sh) to Cloudflare Pages, the project behind web.talqin.app (talqin-web-app unless
# PAGES_PROJECT says otherwise). A Cloudflare API token with "Cloudflare Pages: Edit", in the environment:
#   read -s CLOUDFLARE_API_TOKEN && export CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID=<account id>
#   bash tool/deploy_web.sh
set -euo pipefail
cd "$(dirname "$0")/.."
: "${CLOUDFLARE_API_TOKEN:?read -s CLOUDFLARE_API_TOKEN && export CLOUDFLARE_API_TOKEN}"
: "${CLOUDFLARE_ACCOUNT_ID:?export CLOUDFLARE_ACCOUNT_ID=<the account id>}"
npx --yes wrangler@3 pages deploy build/web --project-name="${PAGES_PROJECT:-talqin-web-app}" --branch=main

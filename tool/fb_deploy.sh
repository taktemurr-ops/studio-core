#!/bin/bash
# Cloud Shell'de: Cloud Functions + Firestore kuralları/indeksleri dağıtımı.
set -e
rm -rf ~/sc2
git clone -q --depth 1 -b redesign https://github.com/taktemurr-ops/studio-core ~/sc2
cd ~/sc2/firebase
npm ci --no-audit --no-fund --prefix functions
unset GOOGLE_CLOUD_QUOTA_PROJECT
npx -y firebase-tools@latest deploy --project oyun-ve-uygulamalar \
  --only functions,firestore:rules,firestore:indexes --non-interactive
echo "DAGITIM_TAMAM"

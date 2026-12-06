#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [ -z "${1:-}" ]; then
	echo "Hata: Commit açıklaması gerekli. Kullanım: ./publish.sh \"kısa açıklama\"" >&2
	exit 1
fi

if [ ! -f "live_catalog.json" ]; then
	echo "Hata: live_catalog.json bulunamadı!" >&2
	exit 1
fi

echo "1) live_catalog.json doğrulanıyor..."
if ! python3 -m json.tool live_catalog.json > /dev/null; then
	echo "Hata: live_catalog.json geçersiz JSON! Yayın durduruldu." >&2
	exit 1
fi

echo "2) JSON geçerli. GitHub Pages'e gönderiliyor..."
git add .
if git diff --cached --quiet; then
	echo "Değişiklik yok; gönderilecek yeni kayıt bulunamadı."
	exit 0
fi

git commit -m "$1"
git push origin main
echo "✦ Yayın tamamlandı!"

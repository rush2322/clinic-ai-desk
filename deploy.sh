#!/usr/bin/env bash
# 클리닉 데모 → GitHub Pages 배포
# 이 저장소의 Pages 소스는 gh-pages 브랜치(/ 루트)입니다.
# (Pickle의 GitHub 앱 토큰에는 Pages 설정 변경 권한이 없어서, gh-pages 브랜치가 생길 때
#  Pages가 자동 생성된 구성을 그대로 사용합니다. 설정을 바꾸려면 저장소 Settings → Pages 에서 직접.)
set -euo pipefail
REPO="rush2322/clinic-ai-desk"
URL="https://rush2322.github.io/clinic-ai-desk/"
cd "$(dirname "$0")"

if ! gh repo view "$REPO" >/dev/null 2>&1; then
  echo "BLOCKED: $REPO 저장소가 없습니다."
  exit 2
fi

git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$REPO.git"

# main = 소스 보관, gh-pages = 실제 서빙 브랜치
git push -u origin main
git branch -f gh-pages main
git push -f origin gh-pages

echo "퍼블리시 완료. 빌드 반영 확인 중..."
for i in $(seq 1 20); do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$URL")
  echo "[$i] HTTP $code"
  [ "$code" = "200" ] && break
  sleep 10
done
code=$(curl -s -o /dev/null -w '%{http_code}' "$URL")
echo "HTTP $code  $URL"
[ "$code" = "200" ]

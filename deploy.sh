#!/usr/bin/env bash
# 클리닉 데모 → GitHub Pages 배포 (저장소가 이미 존재할 때만 동작)
set -euo pipefail
REPO="rush2322/clinic-ai-desk"
cd "$(dirname "$0")"

if ! gh repo view "$REPO" >/dev/null 2>&1; then
  echo "BLOCKED: $REPO 저장소가 없습니다. github.com/new 에서 빈 public 저장소를 먼저 만들어 주세요."
  exit 2
fi

git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$REPO.git"
git push -u origin main

# Pages 활성화 (이미 켜져 있으면 PUT으로 갱신)
if gh api "repos/$REPO/pages" >/dev/null 2>&1; then
  gh api --method PUT "repos/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null
else
  gh api --method POST "repos/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null
fi
echo "Pages 설정 완료"

for i in $(seq 1 30); do
  st=$(gh api "repos/$REPO/pages" --jq '.status' 2>/dev/null || echo pending)
  echo "[$i] status=$st"
  [ "$st" = "built" ] && break
  sleep 10
done

code=$(curl -s -o /dev/null -w '%{http_code}' "https://rush2322.github.io/clinic-ai-desk/")
echo "HTTP $code  https://rush2322.github.io/clinic-ai-desk/"

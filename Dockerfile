# === Week1 커스텀 이미지 (요구사항 7-A: 웹서버 베이스 + 정적 콘텐츠 교체) ===
# 기존 베이스: 공식 nginx:alpine (경량 Alpine Linux 기반 nginx)
FROM nginx:alpine

# [커스텀 포인트 1] 이미지 메타데이터 라벨 → 이미지 출처/용도를 명확히 함
LABEL org.opencontainers.image.title="codyssey-week1-web"
LABEL org.opencontainers.image.description="Week1 custom nginx static server"

# [커스텀 포인트 2] 환경변수 주입 → 설정과 코드 분리 (보너스: 환경변수 활용)
ENV APP_ENV=dev

# [커스텀 포인트 3] 정적 콘텐츠 교체 → 기본 nginx 페이지 대신 우리 앱 서빙
COPY app/ /usr/share/nginx/html/

# [커스텀 포인트 4] 헬스체크 → 컨테이너 상태를 Docker가 주기적으로 점검
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -qO- http://localhost:80/ >/dev/null 2>&1 || exit 1

# nginx 기본 포트
EXPOSE 80

# nginx:alpine 의 기본 CMD(nginx -g 'daemon off;')를 그대로 사용

# Week 1 — 개발 워크스테이션 구축 (Terminal · Docker · Git)

> **채우기 범례** — `✍️` 명령/출력 복붙 자리 · `📷` 스크린샷 자리(`docs/images/`에 저장 후 아래 주석 `<!-- -->` 해제). 긴 출력은 `<details>`로 접기. 토큰·비밀번호는 마스킹.

## 1. 개요

리눅스 CLI·Docker(OrbStack)·Git/GitHub를 직접 세팅해 **재현 가능한 개발 환경**을 구축한다. 이미지/컨테이너 분리, 포트 매핑, 볼륨(데이터 영속성)을 실행 결과로 검증한다. (서울캠퍼스는 `sudo` 제한으로 **OrbStack** 사용 — 실행 시 Docker 엔진 동반 구동, 명령은 동일한 `docker`.)

## 2. 실행 환경

| OS | Shell | Runtime | Docker | Git |
|----|-------|---------|--------|-----|
| ✍️ | ✍️ | OrbStack | ✍️ `docker --version` | ✍️ `git --version` |

## 3. 수행 체크리스트

- [ ] 터미널 조작
- [ ] 권한 변경 (파일 1 + 디렉토리 1)
- [ ] Docker 설치·점검
- [ ] hello-world
- [ ] ubuntu 진입 + attach/exec 차이
- [ ] 커스텀 이미지 빌드/실행
- [ ] 포트 매핑 접속
- [ ] 바인드 마운트 반영
- [ ] 볼륨 영속성
- [ ] Git 설정
- [ ] GitHub/VSCode 연동
- [ ] (보너스) Compose / 환경변수 / SSH

---

## 4. 터미널 조작

```bash
$ pwd ; ls -la
$ mkdir -p ~/codyssey/practice && cd ~/codyssey/practice
$ touch a.txt ; cp a.txt b.txt ; mv b.txt c.txt ; rm c.txt
$ echo hello > a.txt && cat a.txt
# ✍️ 위 명령들의 실제 출력 붙여넣기
```

**절대경로 vs 상대경로**: 절대경로는 `/`부터의 전체 경로(`/home/user/a.txt`)로 현재 위치와 무관하게 고정, 상대경로는 현재 위치 기준(`./a.txt`, `../practice`)이라 위치가 바뀌면 대상도 달라짐.

## 5. 권한 (파일 1 + 디렉토리 1)

```bash
$ ls -l file.txt ; ls -ld mydir          # 변경 전
$ chmod 600 file.txt ; chmod 700 mydir
$ ls -l file.txt ; ls -ld mydir          # 변경 후
# ✍️ 변경 전/후 출력 붙여넣기
```

**표기 해석**: `r=4, w=2, x=1` 합산, 3자리는 소유자/그룹/기타. `644=rw-r--r--`, `755=rwxr-xr-x`.

| 대상 | 전 | 후 | 의미 |
|------|----|----|------|
| file.txt | 644 | 600 | 그룹/기타 읽기 제거 |
| mydir/ | 755 | 700 | 소유자만 접근 |

## 6. Docker 설치·점검

```bash
$ docker --version
# ✍️ 출력
```
<details><summary>docker info 출력</summary>

```text
✍️ docker info 붙여넣기
```
</details>

## 7. Docker 운영 명령

```bash
$ docker pull nginx:alpine ; docker images
$ docker ps ; docker ps -a
$ docker logs <container> ; docker stats --no-stream
# ✍️ 출력 붙여넣기
```

## 8. 컨테이너 실습

```bash
$ docker run hello-world
$ docker run -it ubuntu bash -c 'ls / ; echo inside'
# ✍️ 출력 붙여넣기
```

**attach/exec 차이**: `run -it ... bash` 후 `exit` → 메인 프로세스 종료 → 컨테이너 종료. `-d` 실행 후 `exec -it` 진입 후 `exit` → 컨테이너 유지. `attach`는 메인 프로세스에 직접 붙어 나갈 때 영향 줄 수 있음.

## 9. 커스텀 이미지 (Dockerfile 직접 작성)

베이스 `nginx:alpine` + 정적 콘텐츠 교체 방식. 파일: [`Dockerfile`](./Dockerfile), [`app/`](./app).

| 커스텀 포인트 | 목적 |
|---------------|------|
| `LABEL` | 이미지 출처/용도 명시 |
| `ENV APP_ENV` | 설정과 코드 분리 |
| `COPY app/` | 기본 페이지 → 우리 앱 교체 |
| `HEALTHCHECK` | 컨테이너 상태 점검 |

```bash
$ docker build -t codyssey-week1-web:1.0 .
$ docker run -d -p 8080:80 --name codyssey-web codyssey-week1-web:1.0 ; docker ps
# ✍️ 빌드/실행 출력 붙여넣기
```

## 10. 포트 매핑

**왜 필요한가**: 컨테이너는 격리된 네트워크라, `-p 호스트:컨테이너` 매핑 없이는 호스트에서 내부 포트에 접근 불가.

```bash
$ curl http://localhost:8080
# ✍️ curl 응답 붙여넣기
```

> 📷 주소창(포트 포함) + 응답 화면을 함께 캡처.
<!-- ![포트 8080](docs/images/port-8080.png) -->
<!-- ![포트 8081](docs/images/port-8081.png) -->

## 11. 바인드 마운트 (변경 반영)

```bash
$ docker run -d -p 8082:80 -v $(pwd)/app:/usr/share/nginx/html --name bind-test nginx:alpine
$ echo '<h1>changed!</h1>' >> app/index.html
# ✍️ 실행 출력 붙여넣기
```

> 📷 호스트 파일 수정 전/후 브라우저 화면.
<!-- ![before](docs/images/bind-before.png) -->
<!-- ![after](docs/images/bind-after.png) -->

## 12. 볼륨 (데이터 영속성)

**의미**: 볼륨은 컨테이너 수명과 분리된 저장소 → **컨테이너를 삭제해도 데이터 유지**.

```bash
$ docker volume create mydata
$ docker run -d --name vol-test -v mydata:/data ubuntu sleep infinity
$ docker exec vol-test sh -c 'echo hi > /data/hello.txt; cat /data/hello.txt'
$ docker rm -f vol-test
$ docker run -d --name vol-test2 -v mydata:/data ubuntu sleep infinity
$ docker exec vol-test2 cat /data/hello.txt        # → hi (유지 증명)
# ✍️ 실제 출력으로 교체
```

## 13. Git · GitHub 연동

**Git vs GitHub**: Git = 로컬 버전관리 도구, GitHub = 저장소를 올려 협업하는 원격 플랫폼.

```bash
$ git config --list      # user.name / user.email / init.defaultBranch
# ✍️ 출력 붙여넣기
```

> 📷 VSCode에서 GitHub 로그인 + 저장소 연동된 화면 (토큰 노출 없이).
<!-- ![VSCode 연동](docs/images/github-link.png) -->

---

## 14. 검증 방법 (명령 → 확인 → 증거)

| 항목 | 확인 명령 | 증거 위치 |
|------|-----------|-----------|
| Docker 동작 | `docker info` | §6 |
| 커스텀 이미지 | `docker images` | §9 |
| 포트 매핑 | `curl` / 브라우저 | §10, `docs/images/` |
| 바인드 마운트 | 파일 수정 후 새로고침 | §11, `docs/images/` |
| 볼륨 영속성 | 삭제 후 `cat` | §12 |
| Git 설정 | `git config --list` | §13 |

## 15. 트러블슈팅 (2건 이상)

### 1) `port is already allocated` (8080 충돌)
- **문제**: `-p 8080:80` 실행 시 포트 점유 에러.
- **원인 가설**: 앞서 띄운 컨테이너가 8080 사용 중.
- **확인**: `docker ps`로 점유 컨테이너 발견.
- **해결**: `docker rm -f <name>` 또는 다른 포트(`-p 8081:80`).

### 2) ✍️ 두 번째 (실습 중 실제로 막힌 것)
- **문제**: · **원인 가설**: · **확인**: · **해결**:

## (보너스)

[`docker-compose.yml`](./docker-compose.yml) 로 `docker compose up -d` / `down`. 환경변수 주입, SSH 키 push 등 수행 시 이 아래 추가.

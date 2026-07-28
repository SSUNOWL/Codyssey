# Week 1 — 개발 워크스테이션 구축 (Dev Workstation)

> Terminal · Docker(OrbStack) · Git/GitHub 를 직접 세팅하며 "재현 가능한 개발 환경"을 구축한 기록.
> **이 문서(README) 하나만 읽어도 전체 수행 내용과 증거를 확인**할 수 있도록 작성합니다.

---

## 0. 제출 정보

- **GitHub 저장소**: https://github.com/SSUNOWL/Codyssey  (제출 브랜치: `week1-dev-workstation`)
- **작성자**: <!-- 이름 -->
- **작성일**: <!-- YYYY-MM-DD -->

---

## 1. 프로젝트 개요 (미션 목표 요약)

개발은 코드 작성이 아니라 **환경 세팅**에서 시작한다. 이 미션의 목표는:

- 리눅스 CLI(터미널)로 작업 디렉토리·권한을 다룬다.
- Docker(컨테이너)로 **격리된·재현 가능한 실행 환경**을 만든다.
- Git/GitHub로 **버전 관리·협업 기반**을 세팅한다.
- "이미지와 컨테이너 분리", "포트 매핑", "볼륨(데이터 영속성)"의 **구조적 이유**를 설명할 수 있게 된다.

---

## 2. 실행 환경

| 항목 | 값 |
|------|----|
| OS | <!-- 예: macOS 14 (실습 PC) --> |
| Shell / Terminal | <!-- 예: zsh / iTerm2 --> |
| Container Runtime | OrbStack (Docker 엔진 내장, sudo 불필요) |
| Docker | <!-- `docker --version` 결과 --> |
| Git | <!-- `git --version` 결과 --> |

> 서울캠퍼스는 `sudo` 제한으로 Docker를 직접 설치/데몬 제어하기 어려워 **OrbStack**을 사용한다.
> OrbStack 실행 시 Docker 엔진이 함께 구동되며, 터미널에서는 기존과 동일하게 `docker` 명령을 사용한다.

---

## 3. 수행 항목 체크리스트

- [ ] 터미널 기본 조작(위치/목록/이동/생성/복사/이동·이름변경/삭제/내용확인/빈파일)
- [ ] 권한(r/w/x) 실습 — 파일 1개 + 디렉토리 1개 변경 전/후 비교
- [ ] Docker 설치/점검 (`docker --version`, `docker info`)
- [ ] `hello-world` 실행
- [ ] `ubuntu` 컨테이너 진입 + 내부 명령 + attach/exec 차이 관찰
- [ ] Dockerfile 기반 **커스텀 이미지** 빌드/실행
- [ ] 포트 매핑 접속 증거 (주소창+포트 포함 스크린샷 / `curl`)
- [ ] 바인드 마운트 반영 (호스트 변경 전/후 비교)
- [ ] Docker 볼륨 영속성 (컨테이너 삭제 전/후 데이터 유지)
- [ ] Git 사용자/기본 브랜치 설정 (`git config --list`)
- [ ] GitHub 로그인 + VSCode 저장소 연동 증거
- [ ] 보너스: Docker Compose / 환경변수 / SSH 키

> 증거 이미지는 [`docs/images/`](./docs/images), 원본 로그는 [`docs/logs/`](./docs/logs) 에 저장하고 아래 각 섹션에서 링크한다.

---

## 4. 터미널 조작 로그

> 규칙: **명령어 입력 + 출력 결과**를 함께 기록한다. 절대경로/상대경로도 함께 설명.

```bash
# 현재 위치 확인
$ pwd

# 목록 확인 (숨김 파일 포함)
$ ls -la

# 작업 디렉토리 생성 / 이동
$ mkdir -p ~/codyssey/practice
$ cd ~/codyssey/practice

# 생성 / 빈 파일 생성 / 복사 / 이동(이름변경) / 삭제
$ touch a.txt
$ cp a.txt b.txt
$ mv b.txt c.txt
$ rm c.txt

# 파일 내용 확인
$ echo "hello" > a.txt && cat a.txt
```

**절대경로 vs 상대경로 (설명)**
- 절대경로: 루트(`/`)부터의 전체 경로. 예: `/home/user/codyssey/practice/a.txt`. 현재 위치와 무관하게 항상 같은 곳.
- 상대경로: 현재 위치 기준 경로. 예: `./a.txt`, `../practice`. 현재 위치가 바뀌면 가리키는 대상도 달라짐.

---

## 5. 권한(Permission) 실습

> `r=4, w=2, x=1` 합산. 3자리 = 소유자/그룹/기타. 예: `755 = rwxr-xr-x`, `644 = rw-r--r--`.

```bash
# 변경 전 확인
$ ls -l file.txt        # 예: -rw-r--r--  (644)
$ ls -ld mydir          # 예: drwxr-xr-x  (755)

# 변경
$ chmod 600 file.txt    # 소유자만 읽기/쓰기
$ chmod 700 mydir       # 소유자만 접근

# 변경 후 확인
$ ls -l file.txt        # -rw-------  (600)
$ ls -ld mydir          # drwx------  (700)
```

| 대상 | 변경 전 | 변경 후 | 의미 |
|------|---------|---------|------|
| file.txt | 644 (`rw-r--r--`) | 600 (`rw-------`) | 그룹/기타의 읽기 권한 제거 |
| mydir/ | 755 (`rwxr-xr-x`) | 700 (`rwx------`) | 소유자만 디렉토리 접근 |

---

## 6. Docker 설치 및 기본 점검

```bash
$ docker --version
$ docker info        # 데몬 동작 여부 확인
```
<!-- 출력 결과 붙여넣기 / docs/images 스크린샷 링크 -->

---

## 7. Docker 기본 운영 명령

```bash
$ docker pull nginx:alpine
$ docker images
$ docker ps          # 실행 중
$ docker ps -a       # 전체(중지 포함)
$ docker logs <container>
$ docker stats --no-stream
```
<!-- 각 출력 결과 기록 -->

---

## 8. 컨테이너 실행 실습

```bash
# hello-world
$ docker run hello-world

# ubuntu 진입
$ docker run -it ubuntu bash
root@...:/# ls
root@...:/# echo "inside container"
root@...:/# exit
```

**attach vs exec / 종료·유지 차이 (관찰 정리)**
- `docker run -it ... bash`로 들어간 뒤 `exit` 하면 메인 프로세스가 끝나 **컨테이너도 종료**된다.
- 백그라운드 실행(`-d`) 후 `docker exec -it <c> bash`로 들어가 `exit` 하면 **컨테이너는 계속 유지**된다(메인 프로세스는 그대로).
- `docker attach`는 메인 프로세스에 붙는 것이라 여기서 나가면 컨테이너에 영향을 줄 수 있다.

---

## 9. Dockerfile 기반 커스텀 이미지

- **선택한 베이스**: `nginx:alpine` (요구사항 7-A: 웹서버 베이스 + 정적 콘텐츠 교체)
- **파일**: [`Dockerfile`](./Dockerfile), 앱 소스: [`app/`](./app)

**커스텀 포인트**
| 포인트 | 내용 | 목적 |
|--------|------|------|
| LABEL | 이미지 메타데이터 | 출처/용도 명확화 |
| ENV `APP_ENV` | 환경변수 주입 | 설정과 코드 분리 |
| COPY `app/` | 정적 콘텐츠 교체 | 기본 페이지 대신 우리 앱 서빙 |
| HEALTHCHECK | 상태 점검 | 컨테이너 헬스 모니터링 |

```bash
$ docker build -t codyssey-week1-web:1.0 .
$ docker run -d -p 8080:80 --name codyssey-web codyssey-week1-web:1.0
```
<!-- 빌드/실행 출력 + 스크린샷 링크 -->

---

## 10. 포트 매핑 접속 증거

> `-p <host_port>:<container_port>`. 컨테이너 내부 포트(80)를 호스트 포트(8080)로 노출해야 브라우저가 접속 가능.
> **왜 필요한가**: 컨테이너는 격리된 네트워크를 가지므로, 명시적 매핑 없이는 호스트에서 내부 포트에 접근할 수 없다.

```bash
$ curl http://localhost:8080
```

- 브라우저 접속 스크린샷(주소창+포트 포함): <!-- ![port](./docs/images/port-8080.png) -->
- (2회차 다른 포트 예시) `-p 8081:80` 접속 스크린샷: <!-- ![port](./docs/images/port-8081.png) -->

---

## 11. 바인드 마운트 (변경 반영)

```bash
# 호스트 폴더를 컨테이너에 마운트
$ docker run -d -p 8082:80 -v $(pwd)/app:/usr/share/nginx/html --name bind-test nginx:alpine

# 호스트 파일 수정 → 새로고침 시 즉시 반영 확인
$ echo "<h1>changed!</h1>" >> app/index.html
```
- 변경 전 화면: <!-- ![before](./docs/images/bind-before.png) -->
- 변경 후 화면: <!-- ![after](./docs/images/bind-after.png) -->

---

## 12. Docker 볼륨 (데이터 영속성)

> **왜 필요한가**: 컨테이너를 삭제하면 내부 파일도 사라진다. 볼륨은 컨테이너 수명과 분리된 저장소라 **삭제 후에도 데이터가 유지**된다.

```bash
$ docker volume create mydata
$ docker run -d --name vol-test -v mydata:/data ubuntu sleep infinity
$ docker exec -it vol-test bash -lc "echo hi > /data/hello.txt && cat /data/hello.txt"
hi
$ docker rm -f vol-test                     # 컨테이너 삭제

$ docker run -d --name vol-test2 -v mydata:/data ubuntu sleep infinity
$ docker exec -it vol-test2 bash -lc "cat /data/hello.txt"
hi                                          # ← 데이터 유지 증명
```

---

## 13. Git 설정 및 GitHub 연동

```bash
$ git config --global user.name "<이름>"
$ git config --global user.email "<GitHub 계정 이메일>"
$ git config --global init.defaultBranch main
$ git config --list
```

- **Git vs GitHub 차이**: Git = 로컬 버전관리 도구, GitHub = Git 저장소를 올려 협업하는 원격 플랫폼.
- VSCode에서 GitHub 로그인 + 저장소 연동 스크린샷: <!-- ![github](./docs/images/github-link.png) -->
- ⚠️ 스크린샷/로그에 토큰·비밀번호가 노출되지 않도록 마스킹.

---

## 14. 보너스 (선택)

- [ ] Docker Compose 단일 서비스 — [`docker-compose.yml`](./docker-compose.yml) (`docker compose up -d`)
- [ ] Compose 멀티 컨테이너 + 네트워크 통신 확인
- [ ] 환경변수로 포트/모드 변경
- [ ] GitHub SSH 키 등록 및 push 확인

---

## 15. 트러블슈팅 (문제 → 원인 가설 → 확인 → 해결)

### 1) <!-- 예: 포트 8080 already in use -->
- **문제**:
- **원인 가설**:
- **확인**:
- **해결/대안**:

### 2) <!-- 예: 바인드 마운트 변경이 반영 안 됨 -->
- **문제**:
- **원인 가설**:
- **확인**:
- **해결/대안**:

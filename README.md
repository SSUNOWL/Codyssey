# Week 1 — 개발 워크스테이션 구축 (Terminal · Docker · Git)


## 1. 개요

리눅스 CLI·Docker(OrbStack)·Git/GitHub를 직접 세팅해 **재현 가능한 개발 환경**을 구축한다. 이미지/컨테이너 분리, 포트 매핑, 볼륨(데이터 영속성)을 실행 결과로 검증한다. (서울캠퍼스는 `sudo` 제한으로 **OrbStack** 사용 — 실행 시 Docker 엔진 동반 구동, 명령은 동일한 `docker`.)

## 2. 실행 환경

| OS | Shell | Runtime | Docker | Git |
|----|-------|---------|--------|-----|
| MacOS(15.7.4, 24G517) | zsh 455.1 | OrbStack |  Docker version 28.5.2, build ecc6942 | git version 2.53.0 |

## 3. 수행 체크리스트

- [x] 터미널 조작
- [x] 권한 변경 (파일 1 + 디렉토리 1)
- [x] Docker 설치·점검
- [x] hello-world
- [x] ubuntu 진입 + attach/exec 차이
- [x] 커스텀 이미지 빌드/실행
- [x] 포트 매핑 접속
- [x] 바인드 마운트 반영
- [x] 볼륨 영속성
- [x] Git 설정
- [x] GitHub 연동 (CLI)
- [ ] (보너스) Compose / 환경변수 / SSH

---

## 4. 터미널 조작

```bash
sunj03217920@c3r4s3 ~ % pwd
/Users/sunj03217920
sunj03217920@c3r4s3 ~ % pwd ; ls -la
/Users/sunj03217920
total 40
drwxr-x---+ 21 sunj03217920  sunj03217920   672  7 28 15:10 .
drwxr-xr-x   6 root          admin          192  7 28 11:59 ..
-r--------   1 sunj03217920  sunj03217920     8  7 28 12:52 .CFUserTextEncoding
drwxr-xr-x   8 sunj03217920  sunj03217920   256  7 28 13:04 .docker
-rw-r--r--@  1 sunj03217920  sunj03217920  6148  7 28 15:00 .DS_Store
-rw-------   1 sunj03217920  sunj03217920    20  7 28 15:01 .lesshst
drwxr-xr-x  10 sunj03217920  sunj03217920   320  7 28 12:59 .orbstack
drwxr-xr-x   3 sunj03217920  sunj03217920    96  7 28 12:59 .ssh
drwx------+  3 sunj03217920  sunj03217920    96  7 28 15:00 .Trash
-rw-------   1 sunj03217920  sunj03217920   556  7 28 15:10 .viminfo
drwxr-xr-x   5 sunj03217920  sunj03217920   160  7 28 13:09 .vscode
drwx------   3 sunj03217920  sunj03217920    96  7 28 14:22 .zsh_sessions
drwx------+  5 sunj03217920  sunj03217920   160  7 28 15:00 Desktop
drwx------+  3 sunj03217920  sunj03217920    96  7 28 11:59 Documents
drwx------+  3 sunj03217920  sunj03217920    96  7 28 11:59 Downloads
drwx------@ 78 sunj03217920  sunj03217920  2496  7 28 13:07 Library
drwx------   3 sunj03217920  sunj03217920    96  7 28 11:59 Movies
drwx------+  3 sunj03217920  sunj03217920    96  7 28 11:59 Music
dr-xr-xr-x   3 sunj03217920  sunj03217920    96  7 28 12:59 OrbStack
drwx------+  4 sunj03217920  sunj03217920   128  7 28 11:59 Pictures
drwxr-xr-x+  4 sunj03217920  sunj03217920   128  7 28 11:59 Public
sunj03217920@c3r4s3 ~ % mkdir -p ~/codyssey/practice && cd ~/codyssey/practice
sunj03217920@c3r4s3 practice % touch a.txt
sunj03217920@c3r4s3 practice % cp a.txt b.txt
sunj03217920@c3r4s3 practice % mv b.txt c.txt
sunj03217920@c3r4s3 practice % rm c.txt
sunj03217920@c3r4s3 practice % echo hello > a.txt && cat a.txt
hello
sunj03217920@c3r4s3 practice % 

```

**절대경로 vs 상대경로**: 절대경로는 `/`부터의 전체 경로(`/home/user/a.txt`)로 현재 위치와 무관하게 고정, 상대경로는 현재 위치 기준(`./a.txt`, `../practice`)이라 위치가 바뀌면 대상도 달라짐.

## 5. 권한 (파일 1 + 디렉토리 1)

```bash


sunj03217920@c3r4s3 practice % mkdir mydir
sunj03217920@c3r4s3 practice % ls -l file.txt
-rw-r--r--  1 sunj03217920  sunj03217920  0  7 28 15:37 file.txt
sunj03217920@c3r4s3 practice % ls -ld mydir                               
drwxr-xr-x  2 sunj03217920  sunj03217920  64  7 28 15:38 mydir
sunj03217920@c3r4s3 practice % ls
a.txt		file.txt	mydir
sunj03217920@c3r4s3 practice % chmod 600 file.txt
sunj03217920@c3r4s3 practice % chmod 700 mydir
sunj03217920@c3r4s3 practice % ls -l file.txt
-rw-------  1 sunj03217920  sunj03217920  0  7 28 15:37 file.txt
sunj03217920@c3r4s3 practice % ls -ld mydir
drwx------  2 sunj03217920  sunj03217920  64  7 28 15:38 mydir
sunj03217920@c3r4s3 practice % 

```

**표기 해석**: `r=4, w=2, x=1` 합산, 3자리는 소유자/그룹/기타. `644=rw-r--r--`, `755=rwxr-xr-x`.

| 대상 | 전 | 후 | 의미 |
|------|----|----|------|
| file.txt | 644 | 600 | 그룹/기타 읽기 제거 |
| mydir/ | 755 | 700 | 소유자만 접근 |

## 6. Docker 설치·점검

```bash

sunj03217920@c3r4s3 practice % docker --version
Docker version 28.5.2, build ecc6942
```
<details><summary>docker info 출력</summary>


```text

sunj03217920@c3r4s3 practice % docker info
Client:
 Version:    28.5.2
 Context:    orbstack
 Debug Mode: false
 Plugins:
  buildx: Docker Buildx (Docker Inc.)
    Version:  v0.29.1
    Path:     /Users/sunj03217920/.docker/cli-plugins/docker-buildx
  compose: Docker Compose (Docker Inc.)
    Version:  v2.40.3
    Path:     /Users/sunj03217920/.docker/cli-plugins/docker-compose

Server:
 Containers: 1
  Running: 0
  Paused: 0
  Stopped: 1
 Images: 2
 Server Version: 28.5.2
 Storage Driver: overlay2
  Backing Filesystem: btrfs
  Supports d_type: true
  Using metacopy: false
  Native Overlay Diff: true
  userxattr: false
 Logging Driver: json-file
 Cgroup Driver: cgroupfs
 Cgroup Version: 2
 Plugins:
  Volume: local
  Network: bridge host ipvlan macvlan null overlay
  Log: awslogs fluentd gcplogs gelf journald json-file local splunk syslog
 CDI spec directories:
  /etc/cdi
  /var/run/cdi
 Swarm: inactive
 Runtimes: io.containerd.runc.v2 runc
 Default Runtime: runc
 Init Binary: docker-init
 containerd version: 1c4457e00facac03ce1d75f7b6777a7a851e5c41
 runc version: d842d7719497cc3b774fd71620278ac9e17710e0
 init version: de40ad0
 Security Options:
  seccomp
   Profile: builtin
  cgroupns
 Kernel Version: 6.17.8-orbstack-00308-g8f9c941121b1
 Operating System: OrbStack
 OSType: linux
 Architecture: x86_64
 CPUs: 6
 Total Memory: 15.67GiB
 Name: orbstack
 ID: 63497085-89d4-4348-b47d-fbf3201b70fb
 Docker Root Dir: /var/lib/docker
 Debug Mode: false
 Experimental: false
 Insecure Registries:
  ::1/128
  127.0.0.0/8
 Live Restore Enabled: false
 Product License: Community Engine
 Default Address Pools:
   Base: 192.168.97.0/24, Size: 24
   Base: 192.168.107.0/24, Size: 24
   Base: 192.168.117.0/24, Size: 24
   Base: 192.168.147.0/24, Size: 24
   Base: 192.168.148.0/24, Size: 24
   Base: 192.168.155.0/24, Size: 24
   Base: 192.168.156.0/24, Size: 24
   Base: 192.168.158.0/24, Size: 24
   Base: 192.168.163.0/24, Size: 24
   Base: 192.168.164.0/24, Size: 24
   Base: 192.168.165.0/24, Size: 24
   Base: 192.168.166.0/24, Size: 24
   Base: 192.168.167.0/24, Size: 24
   Base: 192.168.171.0/24, Size: 24
   Base: 192.168.172.0/24, Size: 24
   Base: 192.168.181.0/24, Size: 24
   Base: 192.168.183.0/24, Size: 24
   Base: 192.168.186.0/24, Size: 24
   Base: 192.168.207.0/24, Size: 24
   Base: 192.168.214.0/24, Size: 24
   Base: 192.168.215.0/24, Size: 24
   Base: 192.168.216.0/24, Size: 24
   Base: 192.168.223.0/24, Size: 24
   Base: 192.168.227.0/24, Size: 24
   Base: 192.168.228.0/24, Size: 24
   Base: 192.168.229.0/24, Size: 24
   Base: 192.168.237.0/24, Size: 24
   Base: 192.168.239.0/24, Size: 24
   Base: 192.168.242.0/24, Size: 24
   Base: 192.168.247.0/24, Size: 24
   Base: fd07:b51a:cc66:d000::/56, Size: 64

WARNING: DOCKER_INSECURE_NO_IPTABLES_RAW is set
sunj03217920@c3r4s3 practice % 

```
</details>

## 7. Docker 운영 명령

```bash
$ docker pull nginx:alpine ; docker images
$ docker ps ; docker ps -a
$ docker logs <container> ; docker stats --no-stream
sunj03217920@c3r4s3 Codyssey % docker pull nginx:alpine
docker alpine: Pulling from library/nginx
Digest: sha256:4a73073bd557c65b759505da037898b61f1be6cbcc3c2c3aeac22d2a470c1752
Status: Image is up to date for nginx:alpine
docker.io/library/nginx:alpine
sunj03217920@c3r4s3 Codyssey % docker images
REPOSITORY           TAG       IMAGE ID       CREATED          SIZE
codyssey-week1-web   1.0       77d44a1acd67   19 minutes ago   62.4MB
<none>               <none>    4930c953db58   3 hours ago      62.4MB
nginx                alpine    f0ba77f796e5   12 days ago      62.4MB
ubuntu               latest    de7345b16e94   2 weeks ago      100MB
hello-world          latest    e2ac70e7319a   4 months ago     10.1kB
sunj03217920@c3r4s3 Codyssey % docker ps
CONTAINER ID   IMAGE                    COMMAND                   CREATED          STATUS                    PORTS                                     NAMES
fa2250449a35   ubuntu                   "sleep infinity"          11 minutes ago   Up 11 minutes                                                       vol-test2
ce02d716979d   nginx:alpine             "/docker-entrypoint.…"   15 minutes ago   Up 15 minutes             0.0.0.0:8082->80/tcp, [::]:8082->80/tcp   bind-test
8254554e3c74   codyssey-week1-web:1.0   "/docker-entrypoint.…"   19 minutes ago   Up 19 minutes (healthy)   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   codyssey-web
sunj03217920@c3r4s3 Codyssey % docker ps -a
CONTAINER ID   IMAGE                    COMMAND                   CREATED          STATUS                      PORTS                                     NAMES
fa2250449a35   ubuntu                   "sleep infinity"          11 minutes ago   Up 11 minutes                                                         vol-test2
ce02d716979d   nginx:alpine             "/docker-entrypoint.…"   15 minutes ago   Up 15 minutes               0.0.0.0:8082->80/tcp, [::]:8082->80/tcp   bind-test
8254554e3c74   codyssey-week1-web:1.0   "/docker-entrypoint.…"   19 minutes ago   Up 19 minutes (healthy)     0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   codyssey-web
68b0f70be04d   ubuntu                   "bash -c 'ls / ; ech…"   23 minutes ago   Exited (0) 23 minutes ago                                             nostalgic_mcclintock
271a99e25f7b   hello-world              "/hello"                  23 minutes ago   Exited (0) 23 minutes ago                                             gallant_golick
ffe933717aac   hello-world              "/hello"                  3 hours ago      Exited (0) 3 hours ago                                                cool_williams
sunj03217920@c3r4s3 Codyssey % docker logs codyssey-web
/docker-entrypoint.sh: /docker-entrypoint.d/ is not empty, will attempt to perform configuration
/docker-entrypoint.sh: Looking for shell scripts in /docker-entrypoint.d/
/docker-entrypoint.sh: Launching /docker-entrypoint.d/10-listen-on-ipv6-by-default.sh
10-listen-on-ipv6-by-default.sh: info: Getting the checksum of /etc/nginx/conf.d/default.conf
10-listen-on-ipv6-by-default.sh: info: Enabled listen on IPv6 in /etc/nginx/conf.d/default.conf
/docker-entrypoint.sh: Sourcing /docker-entrypoint.d/15-local-resolvers.envsh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/20-envsubst-on-templates.sh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/30-tune-worker-processes.sh
/docker-entrypoint.sh: Configuration complete; ready for start up
2026/07/28 06:47:32 [notice] 1#1: using the "epoll" event method
2026/07/28 06:47:32 [notice] 1#1: nginx/1.31.3
2026/07/28 06:47:32 [notice] 1#1: built by gcc 15.2.0 (Alpine 15.2.0) 
2026/07/28 06:47:32 [notice] 1#1: OS: Linux 6.17.8-orbstack-00308-g8f9c941121b1
2026/07/28 06:47:32 [notice] 1#1: getrlimit(RLIMIT_NOFILE): 20480:1048576
2026/07/28 06:47:32 [notice] 1#1: start worker processes
2026/07/28 06:47:32 [notice] 1#1: start worker process 30
2026/07/28 06:47:32 [notice] 1#1: start worker process 31
2026/07/28 06:47:32 [notice] 1#1: start worker process 32
2026/07/28 06:47:32 [notice] 1#1: start worker process 33
2026/07/28 06:47:32 [notice] 1#1: start worker process 34
2026/07/28 06:47:32 [notice] 1#1: start worker process 35
192.168.215.1 - - [28/Jul/2026:06:47:35 +0000] "GET / HTTP/1.1" 200 286 "-" "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36" "-"
192.168.215.1 - - [28/Jul/2026:06:47:55 +0000] "GET / HTTP/1.1" 200 286 "-" "curl/8.7.1" "-"
::1 - - [28/Jul/2026:06:48:02 +0000] "GET / HTTP/1.1" 200 286 "-" "Wget" "-"

sunj03217920@c3r4s3 Codyssey % docker stats --no-stream
CONTAINER ID   NAME           CPU %     MEM USAGE / LIMIT     MEM %     NET I/O           BLOCK I/O         PIDS
fa2250449a35   vol-test2      0.00%     2MiB / 15.67GiB       0.01%     830B / 126B       250kB / 0B        1
ce02d716979d   bind-test      0.00%     5.406MiB / 15.67GiB   0.03%     3.89kB / 2.93kB   8.4MB / 8.19kB    7
8254554e3c74   codyssey-web   0.00%     5.809MiB / 15.67GiB   0.04%     4.2kB / 2.54kB    15.2MB / 8.19kB   7

```

## 8. 컨테이너 실습

```bash
$ docker run hello-world
$ docker run -it ubuntu bash -c 'ls / ; echo inside'

sunj03217920@c3r4s3 practice % docker run hello-world
Unable to find image 'hello-world:latest' locally
latest: Pulling from library/hello-world
4f55086f7dd0: Already exists 
Digest: sha256:c3cbe1cc1aa588a64951ac6286e0df7b27fe2e6324b1001c619bb358770c0178
Status: Downloaded newer image for hello-world:latest

Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (amd64)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.

To try something more ambitious, you can run an Ubuntu container with:
 $ docker run -it ubuntu bash

Share images, automate workflows, and more with a free Docker ID:
 https://hub.docker.com/

For more examples and ideas, visit:
 https://docs.docker.com/get-started/

sunj03217920@c3r4s3 practice % docker run -it ubuntu bash -c 'ls / ; echo inside'
Unable to find image 'ubuntu:latest' locally
latest: Pulling from library/ubuntu
ed819469700f: Pull complete 
a3679419df18: Pull complete 
Digest: sha256:3131b4cc82a783df6c9df078f86e01819a13594b865c2cad47bd1bca2b7063bb
Status: Downloaded newer image for ubuntu:latest
bin   dev  home	 lib64	mnt  proc  run	 srv  tmp  var
boot  etc  lib	 media	opt  root  sbin	 sys  usr
inside
sunj03217920@c3r4s3 practice % 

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

sunj03217920@c3r4s3 Codyssey % docker build -t codyssey-week1-web:1.0 .
[+] Building 0.8s (7/7) FINISHED                                docker:orbstack
 => [internal] load build definition from Dockerfile                       0.1s
 => => transferring dockerfile: 1.06kB                                     0.0s
 => [internal] load metadata for docker.io/library/nginx:alpine            0.0s
 => [internal] load .dockerignore                                          0.1s
 => => transferring context: 183B                                          0.0s
 => [1/2] FROM docker.io/library/nginx:alpine                              0.0s
 => [internal] load build context                                          0.1s
 => => transferring context: 953B                                          0.0s
 => CACHED [2/2] COPY app/ /usr/share/nginx/html/                          0.0s
 => exporting to image                                                     0.0s
 => => exporting layers                                                    0.0s
 => => writing image sha256:4930c953db58865ec9322a2b34d8e47cfca21dcf00995  0.0s
 => => naming to docker.io/library/codyssey-week1-web:1.0                  0.0s
sunj03217920@c3r4s3 Codyssey % docker run -d -p 8080:80 --name codyssey-web codyssey-week1-web:1.0  
498a93056d4d908e5cf2ec02257619780edc14b22933cc4b15de454c24402fa5
sunj03217920@c3r4s3 Codyssey % docker ps
CONTAINER ID   IMAGE                    COMMAND                   CREATED         STATUS                            PORTS                                     NAMES
498a93056d4d   codyssey-week1-web:1.0   "/docker-entrypoint.…"   4 seconds ago   Up 3 seconds (health: starting)   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   codyssey-web
sunj03217920@c3r4s3 Codyssey % 

```

## 10. 포트 매핑

**왜 필요한가**: 컨테이너는 격리된 네트워크라, `-p 호스트:컨테이너` 매핑 없이는 호스트에서 내부 포트에 접근 불가.

```bash
$ curl http://localhost:8080

sunj03217920@c3r4s3 Codyssey % curl http://localhost:8080
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Codyssey Week1</title>

</head>
<body>
  <div>Hello World, 김선재의 코디세이 첫주차 첫번째 과제!</div>
</body>
</html>
sunj03217920@c3r4s3 Codyssey % 


```

> 브라우저 접속 화면 (주소창 포트 8080 + 응답).
![포트 8080](docs/images/week1_practice1_app_screenshot.png)


## 11. 바인드 마운트 (변경 반영)

```bash
$ docker run -d -p 8082:80 -v $(pwd)/app:/usr/share/nginx/html --name bind-test nginx:alpine
$ echo '<h1>changed!</h1>' >> app/index.html

sunj03217920@c3r4s3 Codyssey % docker run -d -p 8082:80 -v $(pwd)/app:/usr/share/nginx/html --name bind-test nginx:alpine
ce02d716979d55203e304033080d0d85681fb0d0d942e6dec3e31ef5514386de
sunj03217920@c3r4s3 Codyssey % echo '<h1>changed!</h1>' >> app/index.html
sunj03217920@c3r4s3 Codyssey % curl localhost:8082
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Codyssey Week1</title>

</head>
<body>
  <div>Hello World, 김선재의 코디세이 첫주차 첫번째 과제!</div>
</body>
</html>
<h1>changed!</h1>
sunj03217920@c3r4s3 Codyssey % 

```


![before](docs/images/week1_practice1_app_screenshot.png)
![after](docs/images/week1_practice1_app_screenshot_after.png)


## 12. 볼륨 (데이터 영속성)

**의미**: 볼륨은 컨테이너 수명과 분리된 저장소 → **컨테이너를 삭제해도 데이터 유지**.

```bash
$ docker volume create mydata
$ docker run -d --name vol-test -v mydata:/data ubuntu sleep infinity
$ docker exec vol-test sh -c 'echo hi > /data/hello.txt; cat /data/hello.txt'
$ docker rm -f vol-test
$ docker run -d --name vol-test2 -v mydata:/data ubuntu sleep infinity
$ docker exec vol-test2 cat /data/hello.txt        # → hi (유지 증명)


sunj03217920@c3r4s3 Codyssey % docker volume create mydata
mydata
sunj03217920@c3r4s3 Codyssey % docker run -d --name vol-test -v mydata:/data ubuntu sleep infinity
64d37b2d74a80596ef0d0394d63b66f7e75a9d4d77aa37bb2790842b53d7bccb
sunj03217920@c3r4s3 Codyssey % docker exec vol-test sh -c 'echo hi > /data/hello.txt; cat /data/hello.txt'
hi
sunj03217920@c3r4s3 Codyssey % docker rm -f vol-test
vol-test
sunj03217920@c3r4s3 Codyssey % docker run -d --name vol-test2 -v mydata:/data ubuntu sleep infinity
fa2250449a35639614fa3fc705027e360a69c1bce85ec55704489f1d85932220
sunj03217920@c3r4s3 Codyssey % docker exec vol-test cat /data/hello.txt
Error response from daemon: No such container: vol-test
sunj03217920@c3r4s3 Codyssey % docker exec vol-test2 cat /data/hello.txt
hi
sunj03217920@c3r4s3 Codyssey % 


```

## 13. Git · GitHub 연동

**Git vs GitHub**: Git = 로컬 버전관리 도구, GitHub = 저장소를 올려 협업하는 원격 플랫폼.

```bash
$ git config --list      # user.name / user.email / init.defaultBranch

sunj03217920@c3r4s3 Codyssey % git config user.email "87426901+SSUNOWL@users.noreply.github.com"
sunj03217920@c3r4s3 Codyssey % git config user.name "Sunjae"
sunj03217920@c3r4s3 Codyssey % git config --list
credential.helper=osxkeychain
core.repositoryformatversion=0
core.filemode=true
core.bare=false
core.logallrefupdates=true
core.ignorecase=true
core.precomposeunicode=true
remote.origin.url=https://github.com/SSUNOWL/Codyssey
remote.origin.fetch=+refs/heads/*:refs/remotes/origin/*
branch.week1-dev-workstation.remote=origin
branch.week1-dev-workstation.merge=refs/heads/week1-dev-workstation
branch.week1-dev-workstation.vscode-merge-base=origin/main
branch.main.remote=origin
branch.main.merge=refs/heads/main
user.email=87426901+SSUNOWL@users.noreply.github.com
user.name=Sunjae
sunj03217920@c3r4s3 Codyssey % 

```

GitHub 연동은 VSCode 대신 CLI(git)로 수행했다. 원격 origin이 GitHub 저장소이고 push가 동작하는 것이 연동 증거다.

```bash
$ git remote -v
$ git log --oneline -3
$ git push
# 위 명령을 실행하고 실제 출력을 여기에 붙여넣기 (토큰/민감정보 마스킹)
```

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

### 2) 삭제된 컨테이너에 exec 시도 → `No such container`
- **문제**: `docker exec vol-test cat /data/hello.txt` 실행 시 `Error response from daemon: No such container: vol-test`.
- **원인 가설**: 앞서 `docker rm -f vol-test`로 컨테이너를 이미 삭제함. 컨테이너는 사라졌지만 데이터는 볼륨(mydata)에 남아있음.
- **확인**: `docker ps -a`에 vol-test 없음 / `docker volume ls`에 mydata 존재.
- **해결**: 볼륨을 새 컨테이너(vol-test2)에 연결 → `docker exec vol-test2 cat /data/hello.txt` → `hi`. 볼륨이 컨테이너 수명과 분리됨을 확인.

## 16. 보너스 과제

> compose 파일: [`docker-compose.yml`](./docker-compose.yml) (web + api 2개 서비스, 환경변수 포트). 각 코드블록 실행 후 실제 출력을 붙여넣는다.

### (1) Docker Compose 기초 — 단일 서비스
```bash
$ docker compose up -d
$ docker compose ps
$ curl http://localhost:8080
$ docker compose down
# 실행 후 출력 붙여넣기
```
배움: 실행 명령이 "문서화된 실행 설정(compose.yml)"으로 바뀐다.

### (2) 멀티 컨테이너 + 네트워크 통신
web(nginx) + api(nginx)를 함께 띄우고, web에서 **서비스 이름 `api`** 로 접속되는지 확인.
```bash
$ docker compose up -d
$ docker compose ps                              # web, api 둘 다 Up
$ docker compose exec web wget -qO- http://api   # 서비스명 DNS 해석 → nginx 응답 오면 통신 성공
$ docker compose down
# 실행 후 출력 붙여넣기
```
배움: compose 네트워크에서 컨테이너가 서비스 이름으로 서로를 찾는다(서비스 디스커버리).

### (3) Compose 운영 명령
```bash
$ docker compose up -d       # 실행
$ docker compose ps          # 상태
$ docker compose logs --tail=20   # 로그
$ docker compose down        # 종료
# 실행 후 출력 붙여넣기
```

### (4) 환경변수로 포트 변경
compose의 `${WEB_PORT:-8080}` 를 이용해 호스트 포트를 바꿔 실행.
```bash
$ WEB_PORT=9090 docker compose up -d
$ docker compose ps          # 0.0.0.0:9090->80 확인
$ curl http://localhost:9090
$ docker compose down
# 실행 후 출력 붙여넣기
```
배움: 설정(포트)과 코드의 분리.

### (5) GitHub SSH 키
```bash
$ ssh-keygen -t ed25519 -C "codyssey"     # 이미 키가 있으면 생략
$ cat ~/.ssh/id_ed25519.pub               # 이 공개키를 GitHub > Settings > SSH and GPG keys 에 등록
$ ssh -T git@github.com                    # "Hi SSUNOWL!" 나오면 성공
$ git remote set-url origin git@github.com:SSUNOWL/Codyssey.git
$ git push
# 실행 후 출력 붙여넣기 (주의: 개인키 id_ed25519 원문은 절대 붙여넣지 말 것 — 공개키 .pub 만)
```
배움: HTTPS vs SSH 인증 방식 차이와 보안 습관.

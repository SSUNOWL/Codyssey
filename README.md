# Codyssey

개발자로 성장하는 여정(Odyssey)을 **주차별 미션**으로 기록하는 저장소입니다.

> **관리 방식**: 하나의 저장소, **미션마다 브랜치 1개**.
> `main` 브랜치는 이 인덱스만 두고, 각 미션의 실제 과제물은 해당 브랜치에 있습니다.
> 과제 제출 시 `프로젝트 URL = 이 저장소`, `Branch 명 = 해당 미션 브랜치`로 제출합니다.

## 미션 목록

| 주차 | 미션 | 브랜치 | 제출용 Branch 명 |
|------|------|--------|------------------|
| Week 1 | 개발 워크스테이션 구축 (Terminal / Docker / Git) | [`week1-dev-workstation`](../../tree/week1-dev-workstation) | `week1-dev-workstation` |

## 새 미션 시작하는 법

```bash
# main(인덱스)에서 새 미션 브랜치를 깨끗하게 시작
# 규칙: week<주차>-<미션슬러그>  (예: week1-git-basics, week2-docker-compose)
git checkout main
git checkout --orphan week2-<mission>   # 이전 미션 파일이 섞이지 않도록 orphan 사용
git rm -rf .                            # 작업트리 비우기
# ... 미션 과제물 작성 후 ...
git add -A && git commit -m "week2-<mission>: ..."
git push -u origin week2-<mission>
```

## 공통 규칙

- 폴더/파일명은 영문 + snake_case 기본.
- 각 미션 브랜치의 `README.md` 하나만 읽어도 그 미션의 전체 수행 내용을 파악할 수 있어야 한다.
- 토큰·비밀번호·개인키 등 민감정보는 커밋하지 않는다. (`.gitignore` 참고)

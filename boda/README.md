# Boda 포크 관리

이 브랜치(`boda`)는 [edwardkim/rhwp](https://github.com/edwardkim/rhwp)의 릴리스 태그 위에 Boda용 수정만 얹은 것이다.
Boda 보기 부품(`@boda/viewer`)이 여기서 만든 `@boda/rhwp-core`를 쓴다.

## 원칙

- 원 저장소 파일 수정은 작고 적게 유지한다. 수정 하나가 커밋 하나다(커밋 제목에 `boda:`).
- 고친 것은 가능하면 원 저장소에도 PR로 보낸다. 받아들여지면 다음 판에서 그 커밋을 뺀다.
- Boda 전용 파일은 이 `boda/` 폴더에만 둔다(원 저장소와 충돌하지 않게).

## 판 번호

`<원 저장소 판>-boda.<N>`. 예: `0.9.1-boda.0`은 v0.9.1에 수정 없음, `0.9.1-boda.1`은 그 위 첫 수정.

## 묶기

보통은 GitHub Actions(`.github/workflows/boda-release.yml`)가 한다. 이 포크에서는 이 워크플로만 켜 두고 원 저장소 워크플로는 꺼 둔다.

- 태그 `v<원본 판>-boda.<N>`을 push하면 Linux에서 빌드해 릴리스에 `.tgz`와 `SHA256SUMS`를 올린다.
- 수동 실행(Actions → Boda engine package → Run workflow, N 입력)은 빌드만 하고 결과를 artifact로 남긴다.

로컬에서 묶을 때(Windows에서 빌드하면 WASM 바이트가 CI와 조금 다를 수 있다):

```sh
bash boda/pack.sh <N>        # wasm-pack 빌드 후 boda/dist/boda-rhwp-core-<판>.tgz
SKIP_BUILD=1 bash boda/pack.sh <N>   # 이미 만든 pkg-boda/ 를 그대로 묶음
```

## 원 저장소 새 판으로 옮기기

```sh
git fetch upstream tag vX.Y.Z --no-tags
git rebase --onto vX.Y.Z <이전 태그> boda    # boda 커밋만 새 태그 위로
bash boda/pack.sh 0
```

그다음 Boda에서 `packages/viewer`의 엔진 판을 바꾸고 단위 시험·e2e·화면 비교를 통과시킨다.

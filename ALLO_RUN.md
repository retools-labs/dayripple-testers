# 올로(All.Lo) 시험 실행

기본 워크플로 값은 하루결용이므로 바꾸지 않습니다. 올로 시험은 실행 입력값으로만 덮어씁니다. 🔴 `source_repo` 를 비우면 기본값(하루결 저장소)으로 되돌아가 `allo-shell` 을 못 찾고 빌드가 실패합니다(11/25 실패 사례). 반드시 `source_repo=retools-labs/dayripple-testers -f ref=main` 을 줍니다.

```sh
gh workflow run agent-testers.yml -R retools-labs/dayripple-testers -f source_repo=retools-labs/dayripple-testers -f ref=main -f app_dir=allo-shell -f app_id=kr.retools.alloshell -f framework=native -f android_build="chmod +x gradlew && ./gradlew assembleDebug --build-cache" -f apk_path=app/build/outputs/apk/debug/app-debug.apk -f android_personas=allo-zhtw,allo-ja,allo-zhcn,allo-en,allo-vi -f brief=briefs/allo.md -f model=haiku
```

시작 주소를 바꾸려면 빌드 명령에 `-PalloUrl=https://…`를 추가합니다. 예를 들어 `./gradlew assembleDebug -PalloUrl=https://preview.example.com/`처럼 실행합니다.

결과는 워크플로 산출물을 받은 뒤 `collect.sh`로 복호화합니다.

안전장치: 껍데기는 모든 쓰기 요청을 차단합니다. 단, 올로의 배달비 조회 `POST /api/guide/delivery-quote`만 허용합니다. `tel:`, `sms:`, `intent:`, `line:`, `kakaotalk:`, `market:` 같은 외부 스킴도 열지 않습니다.

되돌리기: `allo-shell/`, `briefs/allo.md`, `ALLO_RUN.md`를 삭제하고 `personas.json`에서 `allo-` 페르소나 5개를 삭제합니다.

## 기기 로그 (11/25 추가)

시험이 끝나면 결과 묶음의 `results/<페르소나>/device_logs/` 에 `logcat_all.txt`, `logcat_filtered.txt`, `exit_info.txt`, `meminfo_end.txt`, `top_activity_end.txt`, `top_activity_timeline.txt`(10초 간격 최상위 화면)가 들어갑니다. 껍데기는 `AlloShell` 태그로 화면 생명주기·메모리 신호·WebView 렌더러 종료를 남깁니다. 되돌리기: `scripts/android/run_agent.sh` 의 `DEVICE_LOG_DIR` 블록 두 곳과 껍데기의 `AlloShell` 로그를 삭제합니다.

## 대조 실험 (첫 탭 이탈이 올로 탓인지 껍데기 탓인지)

올로가 아닌 단추 하나짜리 정적 페이지로 같은 껍데기·같은 에뮬레이터를 시험합니다. 여기서도 첫 탭 이탈이 나면 껍데기 문제로 확정됩니다.

```sh
gh workflow run agent-testers.yml -R retools-labs/dayripple-testers -f source_repo=retools-labs/dayripple-testers -f ref=main -f app_dir=allo-shell -f app_id=kr.retools.alloshell -f framework=native -f android_build="chmod +x gradlew && ./gradlew assembleDebug --build-cache -PalloUrl=file:///android_asset/control.html" -f apk_path=app/build/outputs/apk/debug/app-debug.apk -f android_personas=allo-vi,allo-zhcn -f brief=briefs/allo_control.md -f model=haiku
```

되돌리기: `allo-shell/app/src/main/assets/control.html`·`briefs/allo_control.md`를 삭제하고, 이 문서의 대조 실험 절과 껍데기의 `control.html` 예외 두 곳(`MainActivity`·`RequestGuard`)을 삭제합니다.


## 동의 바 위치 진단용 실행 (#824, 12/4)

시작 주소 끝에 `?atl_debug=consent` 를 붙여 빌드하면 화면 맨 위에 초록 숫자 상자가 뜹니다(시험 폰은 주소를 직접 못 바꾸므로 빌드 때 넣습니다).

```sh
gh workflow run agent-testers.yml -R retools-labs/dayripple-testers -f source_repo=retools-labs/dayripple-testers -f ref=main -f app_dir=allo-shell -f app_id=kr.retools.alloshell -f framework=native -f android_build="chmod +x gradlew && ./gradlew assembleDebug --build-cache -PalloUrl='https://allthatlocal.com/?atl_debug=consent&internal=1&src=tst'" -f apk_path=app/build/outputs/apk/debug/app-debug.apk -f android_personas=allo-zhtw,allo-ja,allo-zhcn,allo-en,allo-vi -f brief=briefs/allo.md -f model=haiku
```

시험 방문 표시(12/6 HQ): 기본 시작 주소는 `https://allthatlocal.com/?internal=1&src=tst` 입니다(`allo-shell/app/build.gradle`). `-PalloUrl` 로 주소를 바꿀 때도 끝에 `internal=1&src=tst` 를 붙입니다(`?` 가 이미 있으면 `&` 로 이어 붙임). 위 `&` 가 셸에서 갈라지지 않게 주소를 작은따옴표로 감쌉니다.

초록 상자가 이동한 새 페이지에서도 남는지는 DEV-ATL 구현에 달려 있어 확인 필요합니다(안 남으면 홈 첫 화면 캡처만 가능).

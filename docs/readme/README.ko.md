<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Hop 앱 아이콘 – 네 줄 애스터리스크">

# Hop

**2.6.3**

- 클립보드: 펼친 목록을 언제든지 다시 접을 수 있습니다.
- 모니터: Apple Silicon에서 프로세서 온도를 냉각 창과 같이 코어 센서에서 읽고, 그래픽 온도는 따로 표시합니다.
- 모니터: 디스크 행에 사용한 공간 대신 남은 공간을 표시할 수 있습니다.

**2.6.2**

- 첫 실행 마법사: ‘건너뛰기’를 누르면 켜진 항목을 모두 보여 주는 요약 화면 하나로 이동하고, 새 단축키 단계에는 전체 스위치가 있어 패널 키를 끌 수 있습니다.
- 설정 → 자동화에서 AI 에이전트(Claude Code, Codex, Cursor, VS Code 등 프로그램)를 연결할 수 있습니다. Hop이 바로 쓸 수 있는 명령이나 설정 블록을 보여 주고, 이후 에이전트가 타이머를 설정하고 작업을 추가하고 트래커를 켤 수 있습니다. MCP 서버인 hopctl mcp로 동작합니다.
- 트래커: 기록을 CSV 또는 JSON으로 내보낼 수 있습니다.
- 설정과 사용 설명서에 검색이 생겼고, 명령 팔레트도 있습니다.
- 소소한 개선: 선반의 이름이 아이콘 아래에 맞게 들어가고, 에이전트 브리지가 CPU를 덜 사용합니다.

**2.6.1**

- 다른 앱이 잠자기를 다시 허용해도 덮개 모드가 Mac을 깨어 있게 유지합니다.
- 모니터에 사용 중인 CPU 코어 수가 표시됩니다(예: 8/10).
- 타이머: 끝나면 알림에서 5분을 더할 수 있습니다. 트래커에 연속으로 활동한 일수가 표시됩니다.
- Shift-클릭으로 클립보드 항목을 열고, 선반에 파일과 폴더도 둘 수 있으며, 숨긴 모듈은 원래 자리로 돌아옵니다. 스크린샷에서 흐림 설정 막대가 항상 화면 안에 유지됩니다.

**2.6.0**

- 새 모듈 프롬프터: 방송이나 발표 중에 화면 위에 읽을 텍스트를 띄웁니다.
- 덮개를 닫은 상태와 냉각 오류 수정.
- 제거 기능이 App Store 앱도 삭제합니다: 전체 디스크 접근 권한 대신 관리자 암호를 요청합니다.
- 기타 사소한 오류 수정.

**2.5.10**

- 덮개를 얼마나 오래 닫아 두었든 다시 열어도 덮개 모드가 유지됩니다.

**2.5.9**

- 덮개 모드는 직접 끄거나 시간이 끝나거나 Mac이 잠자기 또는 종료될 때까지 유지됩니다.
- 토렌트 삭제 메뉴가 한 줄에 들어갑니다. 냉각 알림은 수동 팬 모드가 끝난 뒤에만 나타납니다.

**2.5.8**

- Hop 테스트 빌드가 함께 설치되어 있어도 AI 에이전트의 명령은 항상 Hop으로 전달됩니다.

**2.5.7**

- 덮개를 닫고 화면이 꺼져도 Awake와 덮개 스위치가 약 1분 30초 뒤에 꺼지지 않습니다. 보호 기능이 덮개 스위치를 꺼도 Awake는 계속 작동합니다.

**2.5.6**

- 오디오 믹서를 시작하거나 Hop Mix를 중지해도 Hop이 멈추지 않습니다. 믹서는 클릭하는 즉시 시작 중임을 표시합니다.

**2.5.5**

- 컨트롤이 클릭하는 즉시 반응합니다: 덮개 닫힘 버튼, 냉각 모드, VPN, 네트워크 필터, 키보드 잠금, 로그인 시 실행, 속도 테스트 중지. 거부된 변경은 이유와 함께 되돌아갑니다.
- 앱 제거, 휴지통 비우기, 업데이트 설치, 창 배치 중에도 Hop이 멈추지 않습니다.

**2.5.3**

- 개인 플러그인: 설정에서 파일을 가져올 수 있습니다. 각 플러그인은 처음에는 꺼져 있으며 실행 전에 접근 권한을 요청합니다.
- 냉각 모드는 선택하면 적용되고 모니터에는 확인된 모드가 표시됩니다. 팬이 없는 Mac은 이를 명확히 안내합니다.
- 덮개 스위치와 Awake 타이머는 독립적으로 작동합니다.
- 클립보드 항목에 마우스를 올리면 텍스트나 이미지를 미리 볼 수 있습니다. 단축키는 기본적으로 꺼져 있습니다.

[SDK](../plugins/sdk-v1.md) · [나만의 플러그인 만들기](../plugins/authoring.md)

**macOS 메뉴 막대에 사는 작은 동반자: 타이머, 시간 추적, 할 일, 잠자기 방지,
시스템 모니터, 클립보드 히스토리, 파일 변환기, 창 관리자, 가벼운 토렌트
클라이언트, 화면 캡처, 화면에 그리기, 텍스트 인식 등 더 많은 기능. 필요한 것만 켜서 아이콘의 최대 네 개 탭에 나눠 담습니다.
클릭 한 번이면 필요한 모든 것이 바로 그 자리에.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop이 Homebrew 공식 카탈로그에 들어가려면 별 225개가 필요하고, 별 하나하나가 그 목표에 더 가까워지게 합니다.

📣 [Instagram](https://www.instagram.com/hop.tools/)과 [X](https://x.com/hoptools)에서 Hop을 팔로우하세요.

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · [Deutsch](README.de.md) · [English](../../README.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · **한국어** · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/ko/overview.webp" width="360" alt="Hop 패널 – 도트 매트릭스 디스플레이, 프리셋과 작업-휴식 사이클을 갖춘 메뉴 막대 타이머">

</div>

Hop은 Mac의 메뉴 막대에 자리 잡고 자잘한 유틸리티 여러 개를 대신합니다.
뽀모도로식 타이머, 할 일 목록이 딸린 시간 추적, caffeinate 스타일 잠자기
차단, 시스템 모니터, 클립보드 관리자, 드래그 앤 드롭 파일 변환기, 창 스냅 기능, 앱 방화벽, 그리고 가벼운 토렌트 클라이언트까지 – 가벼운 네이티브 앱 하나에,
자주 쓰는 모듈을 아이콘의 최대 네 개 탭에 나눠 담습니다.


## 다운로드

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – 열어서 `Hop.app`을 응용 프로그램 폴더로 드래그하세요(권장)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – 같은 앱의 일반 아카이브(내장 업데이터가 사용). [최신 릴리스](https://github.com/antonyshakirov/hop/releases/latest) 참고
- 고속 미러: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop은 Apple Developer ID로 서명되고 Apple의 공증을 받았습니다. macOS는 다른 앱과 똑같이 엽니다. 소스 코드는
공개되어 있으며, 내장 업데이트는 Ed25519로 검증됩니다. macOS 14 이상이 필요합니다.

### 2.4.6

### 2.4.5

- 메뉴 막대: 디스크 공간, 메모리, 배터리 등 표시할 정보 선택
- 설정: 용도별로 모듈 그룹화
- 패널: 탭 전환 시 높이 조정

### 2.4.4

- 시간 추적: 기록된 시간을 키보드로 편집할 때 발생하던 문제를 수정했습니다.
- 시간 필드는 숫자와 콜론만 입력할 수 있으며 안내 문구와 입력값의 정렬이 같습니다.

### 2.4.3

- 토렌트: 선택하지 않은 파일이 생성되거나 변경되는 문제를 수정했습니다.
- 시간 추적: 세션 길이를 변경해도 정확한 시작 시간이 유지됩니다.

### 2.4.1

- 메뉴 막대 아이콘을 다시 클릭하면 패널이 숨겨집니다.
- 설정 사이를 이동해도 숫자 필드의 입력이 유지됩니다.
- 탭이 하나이면 설정 및 종료 행이 숨겨집니다. 두 기능 모두 아이콘의 오른쪽 클릭 메뉴에서 사용할 수 있습니다.

### 2.3.2

- 시스템 모니터: 메모리와 그래픽 부하도 메뉴 막대 문제 표시를 켜며, 그래픽 부하에는 자체 임계값이 있습니다.
- 깨우기: 업데이트 후에도 세션과 ‘덮개 닫아도 실행’이 돌아옵니다.

### 2.3.1

- 디스플레이가 두 대일 때 내용이 화면보다 길어도 패널이 메뉴 막대 아래에 그대로 있습니다.

### 2.3.0

- Hop이 완전히 삭제되지 않은 앱의 남은 파일을 찾아 지웁니다.
- macOS 27: 호환성 개선.
- 클립보드: 항목을 우클릭해 파일로 저장할 수 있습니다.
- 토렌트: 토렌트의 파일 하나만 제거할 수 있고, 행을 우클릭하면 메뉴가 열립니다.
- 트래픽 차단: 창에 필터 스위치 추가.
- 기타 버그 수정 및 개선.

### 2.2.1

- ‘트래픽 차단’ 모듈은 필터가 다시 시작될 때 더 이상 알림을 띄우지 않습니다.

### 2.2.0

- 새 모듈 ‘트래픽 차단’: 어떤 프로그램이 어디로 접속하는지 보고, 클릭 한 번으로 프로그램 전체나 주소 하나만 차단하세요.
- Hop이 macOS 27에 맞게 개선되었습니다.
- 텍스트 인식: 업데이트 후 첫 인식도 바로 되며, 결과 창을 열지 설정할 수 있습니다.
- 속도 테스트를 도중에 멈출 수 있습니다.

### 2.1.8

- 버그 수정

## 기능

### 공간

아이콘에는 최대 네 개의 탭을 둘 수 있고, 각 모듈을 원하는 탭으로 끌어다
놓습니다. 타이머는 한쪽에, 모니터는 다른 쪽에, 잘 열지 않는 것은 옆으로.
모듈 옆의 전원 버튼은 모듈을 끕니다. 자리는 그대로 두고 동작만 멈춥니다 – 단축키도, 표시도, 백그라운드 수집도 없습니다.

### 타이머와 사이클

제스처 한 번으로 맞추는 도트 매트릭스 카운트다운: 숫자를 드래그하거나,
전자레인지처럼 시간을 입력하거나, 프리셋을 고르세요. 작업-휴식 사이클
(25/5 뽀모도로, 52/17, 90/15 – 직접 만들 수도 있습니다), 스톱워치,
다른 타이머를 써 보는 동안 돌아가던 타이머를 보관해 주는 스태시,
그리고 재생 중인 미디어까지 멈춰 줄 수 있는 종료 알림. 카운트다운이 끝나면
소리가 한 번 울리고, 초기화할 때까지 숫자가 깜박입니다.

<div align="center">
<img src="https://hop.tools/screens/ko/timer.webp" width="420" alt="Hop – 타이머와 사이클">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### 시간 추적과 할 일

작업은 프로젝트로 묶을 수 있고 각각 합계가 붙습니다. 목록 위 스위치로 오늘·이번 주·전체를 고릅니다. 진행 중인 작업은 지금의 구간을
0부터 세고, 옆의 ✓ 가 그 구간을 닫으면 줄에는 그 기간의 합계가 돌아옵니다. 작업을 열면 모아온 시간 구간이 모두 보여, 길이나 시점을
고치고, 아무도 재지 않은 작업을 더하고, 필요 없는 줄을 지울 수 있습니다. 손으로 한 수정도 같은 목록에 있어 줄들의 합은 언제나 위의
합계와 맞습니다. 하나가 너무 오래 돌면 여덟 시간이 지날 때 배너가 알려 줍니다. 옆에는 별도의 할 일 목록이 있어, 끝낸 항목은 아래로
가라앉습니다.

여러 작업이 동시에 돌아갈 수 있고, 메뉴 막대에는 마지막에 시작한 시계가 보입니다.

작업을 클릭하면 펼쳐집니다. 첫 줄에 전체 제목, 그 아래에 설명, 별표는 즐겨찾기입니다.
할 일에는 날짜와 시간, 반복할 요일을 자유롭게 지정한 알림을 붙일 수 있고, 때가 되면
Hop이 알려줍니다 – '다시 알림'과 '완료'가 있는 배너, 소리, 메뉴 막대 표시. 각각 따로
켜고 끌 수 있습니다.

**당신의 AI 에이전트도 작업을 추가할 수 있습니다.** 목록은 평범한 JSON 파일이고, Hop은
실행 중에도 그 변경을 읽어들입니다. 그래서 에이전트든, 스크립트든, 텍스트 편집기를 연
당신이든 작업을 덧붙이고 그것이 나타나는 모습을 볼 수 있습니다. 명령 파일 실행과 `hop://` 링크도 지원하므로 같은
에이전트나 그 링크로 만든 단축어가 타이머를 시작하고, 알림이 있는 작업을 추가하고,
지금 무엇이 실행 중인지 읽을 수 있습니다.
[docs/automation.md](../automation.md) 참고.

<div align="center">
<img src="https://hop.tools/screens/ko/tracker.webp" width="420" alt="Hop – 시간 추적과 할 일">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### 잠자기 방지

Mac을 15분부터 무제한으로 깨어 있게 합니다. “화면 유지”는 화면도 켜 둡니다.

덮개 버튼은 Awake와 별개로 덮개를 닫고 사용하는 모드를 켜거나 끕니다. ∞를 선택하거나 타이머를 변경하지 않습니다. 호박색은 활성 상태입니다.

덮개를 닫은 상태에서 앱이 잠자기를 막지 않으면 시스템 대기 시간이 지난 후 모드가 꺼집니다. 이후 잠자기는 macOS가 결정하며 팬 모드는 유지됩니다.

이 모드는 시스템 설정에서 한 번 허용하는 백그라운드 서비스로 작동합니다. 서비스는 잠자기와 팬 제어를 스스로 되돌립니다: 전원 없이 배터리가 10%가 될 때, macOS가 과열을 알릴 때, Hop이 종료되거나 충돌한 직후, Hop이 90초 동안 응답하지 않을 때.

업데이트는 덮개 모드와 수동 팬 제어가 꺼질 때까지 기다립니다. Mac을 단단하고 통풍이 잘되는 곳에 놓으세요.

<div align="center">
<img src="https://hop.tools/screens/ko/awake.webp" width="420" alt="Hop – 잠자기 방지">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### 시스템 모니터

CPU와 GPU의 부하와 온도, 메모리와 스왑, 네트워크, 디스크, 배터리 상태와 전력 소모 – 스파크라인
차트가 붙은 실시간 값, 직접 정하는 색상 임계값, °C/°F 전환, 가동 시간 표시까지. 값은 macOS에서
바로 읽어 오며 탭이 열려 있는 동안에만 갱신됩니다. 메모리 행은 macOS가 부족을 알릴 때뿐 아니라,
메모리가 디스크로 많이 밀려났을 때도 알려줍니다.

<div align="center">
<img src="https://hop.tools/screens/ko/system.webp" width="420" alt="Hop – 시스템 모니터">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

냉각: 자동 / 최대 / 고정 속도 / 온도 기준. 수동 제어는 팬이 있는 호환 Mac에서 사용할 수 있습니다.

관리자가 승인한 서비스가 팬을 제어하고 덮개를 닫은 세션을 보호합니다.

업데이트는 덮개 모드와 수동 팬 제어가 꺼질 때까지 기다립니다. Mac을 단단하고 통풍이 잘되는 곳에 놓으세요.

### 클립보드 히스토리

최근에 복사한 100개(최대 300개)의 항목 – 텍스트, 이미지, 파일 – 을 클릭 한
번으로 다시 복사하거나 이전 앱에 바로 붙여넣기. 복사한 파일은 이름으로
기억하고(여러 개면 「이름 +N」), 붙여넣으면 파일 자체가 돌아옵니다. 암호를
비롯한 가려진 입력은 절대 저장되지 않습니다.

기록을 여는 단축키는 기본적으로 꺼져 있습니다. 설정 → 단축키에서 지정하세요. ⌘1–⌘9로 해당 결과를 복사하거나 화살표로 선택하고 return으로 복사합니다. Escape로 창을 닫습니다.

<div align="center">
<img src="https://hop.tools/screens/ko/clipboard.webp" width="420" alt="Hop – 클립보드 히스토리">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### 파일 변환기

이미지, PDF, 비디오, 오디오를 한꺼번에 패널에 드롭하세요. JPEG, PNG, HEIC, AVIF, WebP로 출력, PDF 압축, HEVC 비디오 용량 줄이기 – 변환 전에 실시간으로 정직한 용량 예측을 보여 줍니다. 모든 처리는 로컬에서 이루어집니다. 영상은 변환하면서 화면비도 바꿀 수 있습니다. 9:16, 4:5, 정사각형, 16:9 중에서, 잘라 채우거나 여백을 넣거나 자신의 흐린 복사본 위에 올려서. 압축에는 세기 조절이 생겨서, 변환 전에 알려 준 크기가 그대로 나옵니다.

버튼 하나로 영상을 올릴 곳에 맞춥니다 – reels·feed·tiktok·shorts·youtube – 화면비, 해상도, 압축 정도를
플랫폼 권장값대로 맞추고, 그 결과 비트레이트를 슬라이더 옆에 보여 줍니다. MKV와 WebM은 먼저 MP4로 다시 담습니다(macOS는 둘
다 열지 못합니다). 작은 도우미를 한 번만 내려받습니다. Pages·Numbers·Keynote 문서는 앱이 직접 묶음으로 내보냅니다:
PDF, 또는 docx·xlsx·pptx.

웹 페이지도 변환됩니다: 주소를 붙여 넣거나 저장한 페이지를 떨어뜨리면 PDF, docx,
Markdown, RTF 또는 일반 텍스트로 나옵니다.

<div align="center">
<img src="https://hop.tools/screens/ko/converter.webp" width="480" alt="Hop – 파일 변환기">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### 창 관리자

존 글리프를 클릭하거나 ⌃⌥ 단축키를 누르면 창을 절반, 4분의 1, 3분의 1,
가운데로 스냅 – 별도의 앱이 필요 없습니다.

<div align="center">
<img src="https://hop.tools/screens/ko/windows.webp" width="420" alt="Hop – 창 관리자">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### 토렌트

같은 패널 안의 가벼운 BitTorrent 클라이언트: .torrent 파일을 드롭하거나
magnet 링크를 붙여넣고, 내려받을 파일을 정확히 골라 보세요 – 다운로드
전은 물론 진행 중에도 가능합니다. 일시 정지, 재개, 시딩을 지원하고,
비율 1.0에서 자동으로 멈추는 옵션도 있습니다. 이 모듈은 기본적으로
꺼져 있으며, 켜면 오픈 소스 엔진을 작은 별도 다운로드(~26 MB, 서명
검증)로 받아 오고, 이 엔진은 로컬 포트로만 Hop과 통신합니다. Hop을
.torrent 파일과 magnet 링크의 기본 앱으로 지정할 수도 있습니다.

<div align="center">
<img src="https://hop.tools/screens/ko/torrents.webp" width="420" alt="Hop 토렌트 – 메뉴 막대 패널의 가벼운 BitTorrent 클라이언트">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### 파일 압축

모듈의 줄이 창을 열고, 파일은 그 창에 놓습니다 – ⌘V도 되고 여러 파일을 한 번에 넣을 수 있습니다.
추가한 것은 목록에서 기다리다가 버튼을 누르면 실행됩니다: 압축 파일은 풀리고, 나머지는 하나의 압축
파일로 묶입니다. 결과는 기본으로 데스크탑에 놓이며, 원본 옆이나 원하는 폴더도 고를 수 있습니다.
zip, rar, 7z, tar, tar.gz, tar.bz2, tar.xz, gz를 지원합니다. rar과 7z은 처음 만났을 때 약 6 MB짜리
작은 도우미를 서명 확인 후 내려받습니다. Hop은 rar을 풀지만 만들지는 않습니다. 독점 형식이기
때문입니다. 설정의 «압축 파일의 기본 앱을 Hop으로»는 Apple 앱이 맡지 않는 rar만 제안하고,
rar은 서드파티 앱에서 도로 가져올 수 있습니다. zip, 7z과 기본 형식은 «압축 유틸리티»에 그대로 둡니다. 모듈이 숨겨져 있어도
동작하며, 카드는 실제 상태를 보여 줍니다. 그래서 Finder가 이미 다른 앱에 넘긴 기본 앱 자리를 차지하고 있다고 내세우는 일이 없습니다. Finder에서 압축 파일을 두 번 클릭하면 파일 바로 옆에 풀리고, 작은 진행 창이 따로 뜹니다. 실패해도 숨겨진 것이 남지 않습니다. Hop이 여는 파일에는 형식이 적힌 고유 아이콘이 붙어, 폴더를 한눈에 알아볼 수 있습니다.

<div align="center">
<img src="https://hop.tools/screens/ko/archives.webp" width="480" alt="Hop – 파일 압축">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### 문서

변환기가 문서를 익혔습니다. markdown → PDF는 Hop이 직접 조판하고, Word
파일(.docx, .doc, .rtf) → PDF 또는 markdown, PDF의 본문을 markdown으로 뽑아낼
수도 있습니다. 스캔한 페이지는 Apple의 Vision이 읽습니다. 전부 네이티브에
오프라인이며, 내장 오피스도 추가 다운로드도 없습니다.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### 색상 스포이트

시스템 확대경으로 화면의 어떤 색이든 집으면 목록에 남습니다. 각 줄은 hex, rgb, hsl을 저마다의
칸에 담고, 누른 표기가 복사됩니다. 커서 밑에서 순서가 바뀌지 않고, 몇 개를 보관할지와 몇 줄을
보여 줄지는 설정이며, 화면 기록 권한도 필요 없습니다. 확대경은 색 하나만 돌려줍니다.

<div align="center">
<img src="https://hop.tools/screens/ko/colors.webp" width="420" alt="Hop – 색상 스포이트">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### 텍스트 인식

화면 영역을 잡거나, 창에 이미지를 끌어다 놓거나 ⌘V로 붙여넣으세요. 그 안의 텍스트와 QR 코드가
읽고 고치고 복사할 수 있는 창에 나오고, 동시에 클립보드 기록에도 들어갑니다. 줄바꿈이 유지되어
표나 코드 조각도 읽을 수 있습니다. 인식은 Apple의 Vision이며 전부 이 Mac 안에서 이뤄집니다.

인식 결과에 웹 주소가 있으면 「링크 열기」 버튼이 나타납니다. 청구서 QR 코드의 링크가 휴대폰
없이 브라우저에서 바로 열립니다. 웹 주소만 해당합니다. 스캔한 코드는 외부에서 온 입력이므로
전화번호나 Wi-Fi 비밀번호, 연락처 카드는 그대로 텍스트로 남습니다.

<div align="center">
<img src="https://hop.tools/screens/ko/recognition.webp" width="480" alt="Hop – 텍스트 인식">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### 스크린샷

영역을 잡거나, 포인터 아래의 창 또는 화면 전체를 찍으면 편집기가 이미지를 담은 채 열립니다. 연필, 형광펜, 화살표, 도형, 번호 매긴 단계, 텍스트로 표시하고, 보이면 안 되는 것은 흐리게나 모자이크로 가리세요. 가리키는 곳만 남기고 나머지를 흐리게 할 수도 있습니다. 그런 다음 파일로 저장하거나 클립보드에 복사합니다.

같은 영역은 키 하나로 다시 찍을 수 있습니다. 같은 화면을 연속으로 찍을 때 필요한 것이 바로 이것입니다. 이미지는 페이지용으로 꾸밀 수 있습니다: 배경, 주변 여백, 둥근 모서리, 그림자, 브라우저 프레임, 그리고 텍스트나 이미지로 된 나만의 워터마크.

<div align="center">
<img src="https://hop.tools/screens/ko/shot.webp" width="480" alt="Hop – 화면 캡처 편집기">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### 화면 위에 그리기

통화, 녹화, 리뷰 중에 화면 위에 바로 그리세요: 연필, 아래 글자가 읽히는 넓은 형광펜, 화살표, 도형, 번호 매긴 단계. 사라지는 잉크는 포인터를 뗀 뒤 몇 초 만에 스스로 사라지므로, 말하다 말고 지울 필요가 없습니다. 돋보기와 흐리기는 움직이는 화면 위에서도 동작합니다. 세부를 확대해 통화 참가자 모두에게 보여 주거나, 있어서는 안 될 이름을 가릴 수 있습니다.

스위치 하나로 아래 앱에 클릭을 돌려주면서 표시는 화면에 남길 수 있어, 메모를 눈앞에 둔 채 계속 작업할 수 있습니다. 「저장」과 「복사」는 화면과 그림을 함께 담습니다. 화면 전체를 공유할 때 상대에게 표시가 보입니다. 창 하나만 공유하면 macOS가 그 창만 합성하며, 어떤 레이어도 끼어들 수 없습니다.

<div align="center">
<img src="https://hop.tools/screens/ko/annotate.webp" width="480" alt="Hop – 화면에 그리기">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### 키보드 잠금

1분, 5분, 15분 – 또는 ∞ – 를 누르면 키보드 전체가 반응하지 않아, Mac을 끄거나 덮개를 닫지 않고도
닦을 수 있습니다. 전체 화면 덮개가 상황을 알려 주고 메뉴 막대 아이콘은 키보드로 바뀝니다. 푸는
방법은 넷입니다: 덮개의 버튼, 패널의 버튼, 패널 열기, esc + shift 5초 길게 누르기. 전원 키의 짧은 누름도
삼켜지지만, 길게 누르면 여전히 Mac이 강제로 꺼집니다. 그것은 하드웨어가 처리하기 때문입니다.

<div align="center">
<img src="https://hop.tools/screens/ko/keyboard.webp" width="480" alt="Hop – 키보드 잠금">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### 속도 테스트

한 번 누르면 macOS 자체의 networkQuality가 Apple 서버를 상대로 회선을 잽니다. 내려받기, 올리기, 응답성이 나오고 마지막 결과는 줄에 남습니다.

<div align="center">
<img src="https://hop.tools/screens/ko/speed.webp" width="420" alt="Hop – 속도 테스트">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### 메뉴 막대 아이콘

아이콘에는 작은 표시가 붙습니다. 흐르는 시간, 잠자기 방지, 울린 알림, VPN이 켜져 있는 동안의 점(아무것도 지나가지 않으면 주황), 토렌트가 오가는 동안의 화살표 – 컬러든 단색이든, 각각 끌 수 있습니다. Hop의 창들은 열려 있는 동안 Dock에 나타나므로, 클릭하면 패널을 열지 않고 창이 돌아오고, 마지막 창과 함께 아이콘도 사라집니다.

### 테마, 단축키, 안전 모드

필름 그레인 질감의 어두운 테마와 밝은 테마, 전역 단축키, 로그인 시 실행, 그리고 앱을 충돌 반복에서 꺼내 주는 안전 모드 – 모두 하나의 설정 창 안에.

<div align="center">
<img src="https://hop.tools/screens/ko/settings.webp" width="480" alt="Hop – 설정">
</div>

### VPN

Mac이 아는 모든 VPN을, 어느 회사 것이든 각각 스위치와 함께. Hop은 목록을 시스템 설정에서
바로 읽습니다. 어제 설치한 클라이언트는 저절로 나타나고, 지운 것은 사라집니다. 여기서
추가하거나 설정할 것은 없고, 특정 업체 지원을 기다릴 필요도 없습니다.

아무것도 열지 않고 연결하고 끊습니다. 터널이 서 있는 동안에는 메뉴 막대 아이콘 모서리에 작은 점이 다른 표시들과 나란히 켜지므로 패널을 닫아 둔 채로도 보입니다. 무언가 지나가는 동안에는 초록, 터널은 켜져 있는데 아무것도 돌아오지 않으면 주황이 되어 조용히 죽은 연결이 멀쩡해 보이지 않습니다. 어느 줄인지는 패널이 표시합니다. 이름을 누르면 국가를 고르거나 설정을 바꿔야 할 때를 위해 그 VPN의 창이 열리고, 창을
닫으면 Hop이 앱을 종료합니다. 일주일에 두 번 만지는 스위치 때문에 앱이 Dock과 메뉴 막대에 계속 머물 일은 없습니다. 연결은 유지됩니다 – 터널을 붙잡는 것은 앱이 아니라
시스템이니까요.

행에는 클라이언트가 스스로 알린 것만 나옵니다: 이름과, 괄호 안에 구성이 덧붙이는 것,
보통은 국가입니다. 서버 주소로 국가를 추측하지는 않습니다. 주소 등록부가 말해주는 것은
대역이 어디에 등록됐는지이지 장비가 어디 있는지가 아니며, 틀린 국가를 자신 있게 보여 주는
것은 아무것도 보여 주지 않는 것보다 나쁩니다.

이 점은 설정에서 끌 수 있습니다. 모듈과 스위치는 그대로 동작합니다.

<div align="center">
<img src="https://hop.tools/screens/ko/vpn.webp" width="420" alt="Hop – VPN 스위치">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### 트래픽 차단

Mac에서 어떤 프로그램이 인터넷에 연결되는지, 어디로 연결되는지 보고 그중 무엇이든 차단하세요. 연결된 모든 프로그램은 접속한 주소와 함께 나타납니다. 이름을 한 번 클릭하면 프로그램 전체를 네트워크에서 끊을 수 있습니다. 열어 보면 주소 하나만 따로 차단할 수도 있습니다 – 예를 들어 라이선스 확인만 막고 나머지 트래픽은 그대로 통과시키는 식입니다. 규칙은 프로그램이 한 번도 연결되기 전에 미리 정해 둘 수 있습니다: 설치된 모든 앱이 목록에 나오고, 파일에서 불러온 주소 목록(한 줄에 하나, 또는 hosts 파일)은 모든 프로그램에 대해 한꺼번에 차단됩니다. 패널의 행은 차단 수를 세고, 그 뒤의 창은 나머지를 담고 있으며, 바꿔도 행의 위치는 그대로 유지됩니다.

Hop은 바로 이 일을 위해 macOS가 제공하는 네트워크 필터로 이 작업을 합니다. LuLu와 Little Snitch가 쓰는 것과 같은 종류입니다. 처음에는 macOS가 시스템 설정에서 허용해 달라고 요청합니다. 필터는 연결의 첫 패킷에서 판단하며 절대 안을 들여다보지 않습니다 – 서버 전체를 차단할 뿐 그 안의 한 페이지를 막는 게 아니며, Hop은 아무것도 복호화하지 않습니다. 필터가 멈추더라도 인터넷은 계속 작동합니다 – 필터가 돌아올 때까지 아무것도 차단되지 않습니다 – 모듈을 끄면 멈추는 것은 당신이 설정한 차단이지 인터넷이 아닙니다.

모듈은 기본적으로 켜져 있고 조용히 작동합니다: 규칙이 없으면 모두 통과합니다. 새 연결에 대해 물어볼지는 설정 항목입니다 – 켜면 규칙이 없는 연결에 대해 화면 오른쪽 위 카드가 물어봅니다. 그 주소만인지, 프로그램 전체인지 고를 수 있습니다.

<div align="center">
<img src="https://hop.tools/screens/ko/network.webp" width="560" alt="Hop – 트래픽 차단: 프로그램, 주소, 허용과 차단">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### 앱

하루 종일 여는 프로그램을 격자에 모아 두면 응용 프로그램 폴더를 거치지 않고 한 번의 클릭으로 열립니다. + 를 눌러 고르거나 Finder에서
끌어다 놓으세요. 한 줄에 아홉 개, 최대 여덟 줄까지 들어갑니다.

아이콘을 끌어 자리를 바꿉니다. 노란 선이 어느 두 아이콘 사이에 놓일지 보여 주고 나머지는 홈 화면처럼 비켜섭니다. 편집 버튼을 누르면
아이콘이 흔들리고 각각 ✕ 가 생기며 격자에 이름을 붙일 수 있습니다. 앱을 눈으로 알아본다면 그 자리에서 아이콘 아래 이름을 끌 수도
있습니다. 격자는 얼마든지 만들 수 있습니다. 일은 한 공간에, 나머지는 다른 공간에, 각각 다른 앱을 담습니다.

격자는 모듈을 배치하는 곳에서 만들고 지웁니다. 설정에서도, 모듈 표 자체에서도 가능하며 표 안 칩의 ✕ 가 격자를 완전히 삭제합니다. 새
격자는 비어 있고 채우기 전까지 그렇다고 알려 줍니다.

<div align="center">
<img src="https://hop.tools/screens/ko/apps.webp" width="420" alt="Hop – 앱 격자">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### 앱 삭제

앱을 이 줄에 끌어다 놓거나 설치된 목록에서 고르면, 서른 곳쯤에 남긴 것까지 함께 사라집니다: application support, 캐시, 환경설정, 컨테이너, launch agents, 플러그인, 설치 영수증 등. 목록의 각 앱에는 크기가 적혀 있습니다(본체와 데이터를 나눠서). 이미 휴지통에 있는 앱도 알아봅니다. 식별자는 휴지통 속 번들에서 읽거나, 그 이름을 담은 잔여물에서 추론합니다.

무엇도 즉시 삭제하지 않습니다. 전부 휴지통으로 가므로 실수의 대가는 복원 한 번이지 파일이 아니며, macOS가 내주지 않는 것은 조용히 건너뛰지 않고 이유와 함께 이름을 밝힙니다.

<div align="center">
<img src="https://hop.tools/screens/ko/uninstall.webp" width="480" alt="Hop – 앱을 남긴 것까지 함께 삭제">
</div>

같은 모듈이 아무것도 지우지 않고 정리도 합니다: 캐시를 안고 있는 모든 앱을 큰 순서로, 다운로드·데스크탑·서류에 남은 설치 파일, 오래전에 지운 앱의 데이터, 그리고 휴지통과 그 크기. 체크 하나로 한 섹션 전체. 일부러 건드리지 않는 것도 함께 적힙니다 – 캐시와 데이터가 한 폴더에 있는 컨테이너, 어느 메신저의 이십여 기가바이트 같은 것. 어느 쪽을 버려도 되는지는 그 앱 자신만 알기 때문입니다.

<div align="center">
<img src="https://hop.tools/screens/ko/clean.webp" width="480" alt="Hop – 캐시·설치 파일·잔여물·휴지통 정리">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### 사운드

오디오 기기를 선택하고 음량을 조절합니다. 이 마이크만 음소거합니다. 다른 마이크를 사용하는 앱은 영향을 받지 않습니다

최대 10초간 녹음합니다. 중지한 후 들어보세요. 녹음은 창을 닫을 때까지 메모리에만 저장됩니다. 기본값은 macOS에서 선택한 장치를 따릅니다.

믹서를 시작하면 앱별로 볼륨을 조절할 수 있습니다. 각 입력에 최대 200% 게인, 소음 제거 및 저음을 적용할 수 있습니다. 앱에서 Hop Input을 선택하여 처리된 믹스를 사용하세요. 창을 닫아도 믹서는 계속 작동합니다. 중지하면 입력이 해제됩니다.

## 언어

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – 앱은 처음부터 시스템 언어를 그대로
따라갑니다.

## 프로젝트 응원하기

Hop은 무료이고 앞으로도 그렇습니다. 메뉴 막대의 한 자리를 얻었다면, 자발적인 후원이 새 기능을
내고 기존 기능을 다듬는 데 도움이 됩니다. 사는 것은 시간뿐입니다.

**[→ Hop 후원하기](https://web.tribute.tg/d/Nvk)**

## 개인정보 보호 – 그리고 권한을 안심하고 줘도 되는 이유

**Hop은 아무것도 수집하지 않습니다. 지금도, 나중에도.** 자체 서버도, 분석도, 텔레메트리도,
계정도, 크래시 리포트도 없습니다. 아래의 모든 권한은 그것이 필요한 기능을 실제로 쓸 때만
macOS가 묻고, 오직 그 기능을 위해 존재합니다. 곁다리로 무언가를 모으는 일은 없습니다.
믿어 달라고 할 필요도 없습니다. 앱은 오픈 소스이고, 수집할 코드 자체가 없습니다. 이 저장소에서
트래킹 SDK나 분석 호출을 찾아보세요. 없습니다.

모든 것이 로컬에서 동작합니다: 서버도, 분석 도구도, 계정도 없습니다.
앱이 네트워크에 접근하는 것은 업데이트를 확인할 때, 내장 속도 측정을
실행할 때, 그리고 – 토렌트 모듈을 켰다면 – 엔진을 한 번 받아 오고
토렌트 트래픽 자체를 주고받을 때뿐입니다. 업데이트 확인은 사용 중인
버전만 보내며, 사용자나 Mac을 식별하는 정보는 담기지 않습니다.
업데이트와 토렌트 엔진은 서명된 아카이브로 배포되며 설치 전에 Ed25519
서명으로 검증됩니다.

위의 `downloads` 배지는 모든 릴리스 파일의 내려받기를 전부 더한 수입니다. Apple Silicon과
Intel 디스크 이미지, 그리고 zip 빌드를 함께 셉니다. 내려받기는 한 번씩
모두 세므로, 다섯 버전을 손수 받은 Mac은 다섯이 됩니다. 그 컴퓨터에 앱이
다섯 번 도착했기 때문입니다. 자동 업데이트는 이 수에 들어가지 않습니다. 업데이터는
hop.tools에서 받아 오고 릴리스 파일은 건드리지 않기 때문입니다. zip에
딸려 오는 서명 파일도 세지 않습니다. 집계는 GitHub이 파일별로 직접 하므로, 이
숫자를 만들기 위해 당신에 대해 측정하는 것은 없습니다. 앱은 어떤 식별자도 보내지
않고, 이 사이트의 기록도 숫자에 들어가지 않습니다.

## 권한

Hop은 그 권한이 필요한 기능을 실제로 쓸 때만 권한을 요청하며, 앱의 설정 창에
모든 권한과 현재 상태가 정리되어 있습니다:

- **마이크** – 레벨을 확인하려면 macOS 설정에서 마이크 접근을 허용하세요

- **네트워크 – hop.tools** – 업데이트 확인과 내려받기, 그리고 선택 도구
  두 가지(토렌트 엔진, 7-Zip 압축 도우미)
- **네트워크 – 토렌트, 속도 측정** – 토렌트 모듈이 켜져 있을 때 다른 피어와의
  트래픽. 속도 측정은 macOS의 networkQuality로 Apple 서버를 상대로 합니다
- **손쉬운 사용** – 아래 앱에 붙여넣기, 창 관리자, 키보드 잠금
- **화면 기록** – 영역을 잡을 때의 텍스트 인식, 스크린샷, 그리기 레이어의 돋보기와 흐리기에
  필요합니다. 색상 스포이트에는 필요 없습니다
- **알림** – 타이머 알림과 토렌트 완료 소식
- **네트워크 필터** – 한 번, 트래픽 차단을 위해: macOS가 시스템 설정에서 Hop의 필터를 허용해 달라고 요청합니다. 필터가 보는 내용은 이 Mac에만 남습니다
- **관리자 암호** – 한 번, 덮개를 닫은 모드를 위해(pmset은 root 전용)
- **로그인 시 열기** – 직접 켜기 전에는 꺼져 있습니다

켜지 않은 모듈을 위해 무언가를 묻지 않습니다. 실행할 때 올 수 있는 유일한 요청은 네트워크 필터로, 트래픽 차단이 추가된 업데이트 이후 한 번뿐입니다. 그 모듈은 기본적으로 켜져 있습니다.
분석도, 텔레메트리도, 계정도, 크래시 리포트도 없습니다. hop.tools에는 새 버전이 있는지
묻기 위해서만 접속하고, 동의하면 그것 또는 두 가지 선택적 도우미 중 하나를 내려받습니다.
나머지는 모두 이 Mac에 남습니다: 클립보드 기록, 기록한 시간, 할 일 목록, 인식한 텍스트, 집은 색.

위의 모든 권한은 기능이 동작하기 위한 것이며 그 밖의 목적은 없습니다. 믿어 달라고 할 필요도
없습니다. Hop은 오픈 소스이고, 무언가를 수집할 코드 자체가 없습니다 – 이 저장소에서 직접 읽어
보세요. 앱의 설정 창에는 «앱 권한» 페이지가 있어 같은 목록과 각 권한의 현재 상태를 보여 줍니다.

1.10.0으로 업데이트하면 모든 권한이 한 번 지워지고 다시 요청됩니다. 권한은 코드 서명에
묶이는데, Apple이 서명하면서 Hop의 서명이 바뀌었습니다. 이전 서명에 준 권한은 목록에
남아 있어도 더는 작동하지 않았습니다. 1.10.0부터는 권한이 업데이트 후에도 유지됩니다.

웹사이트: [hop.tools](https://hop.tools)

## 무료인 이유

Hop은 완전히 무료입니다. 체험판도, 프로 버전도, 인앱 구매도 없습니다. 광고도, 데이터 수집도, 계정도 없어 수익화할 것도, 팔 것도 없습니다. 개인 프로젝트입니다. 제가 쓰려고 Hop을 만들어 매일 사용하고 있고, 그저 공유할 뿐입니다. 쓸모가 있다면 다른 사람에게도 알려 주세요. 그리고 힘을 보태고 싶다면, 이제 Hop을 후원하는 방법도 있습니다 – 그저 선물일 뿐, 대가는 아무것도 없습니다.

## 소스에서 빌드하기

Swift Package Manager, macOS 14+, 외부 의존성 없음:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

개발 워크플로, 릴리스 파이프라인, 동작 명세는
[docs/development.md](../development.md)와 [docs/spec.md](../spec.md)에
있습니다.

## 프로젝트 응원하기

세 가지 방법, 어느 것이든 반갑습니다:

- **[후원으로 Hop 돕기](https://web.tribute.tg/d/Nvk)** – 그대로 새 기능과 수정에
  들어갑니다. 자발적이고, 보상도 없고, 유료 기능도 없습니다. 모든 모듈은 모두에게 같습니다.
- **[저장소에 별 주기](https://github.com/antonyshakirov/hop/stargazers)** – 다른
  사람들은 별을 보고 찾아옵니다.
- **[이슈 남기기](https://github.com/antonyshakirov/hop/issues)** – 버그 신고나
  아이디어도 그만큼 값집니다.

## 만든 사람과 라이선스

[Anton Shakirov](https://www.antonshakirov.com/en)가 만들었습니다.
[MIT 라이선스](../../LICENSE)로 배포합니다: 자유롭게 사용하고 수정하되
저작권 고지는 남겨 주세요 – 이 앱을 자신의 작품인 것처럼 내세우는 것은
라이선스 위반입니다.

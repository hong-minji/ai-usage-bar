<h1 align="center">AI Usage Bar</h1>

<p align="center">
  <b>Claude · ChatGPT · Gemini의 남은 사용량을 Mac 메뉴바 한 줄로.</b><br>
  한도가 얼마나 남았는지 보려고 설정 페이지를 열지 않아도 됩니다.
</p>

<p align="center">
  <a href="https://github.com/hong-minji/ai-usage-bar/releases/latest"><img src="https://img.shields.io/github/v/release/hong-minji/ai-usage-bar?label=release&color=0a0a0c" alt="최신 릴리스"></a>
  <img src="https://img.shields.io/badge/macOS-13%2B-0a0a0c?logo=apple&logoColor=white" alt="macOS 13 이상">
  <img src="https://img.shields.io/badge/Apple%20Silicon%20%2B%20Intel-universal-3186FF" alt="Apple Silicon과 Intel 공용">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-10A37F" alt="MIT 라이선스"></a>
  <a href="https://github.com/hong-minji/ai-usage-bar/actions/workflows/ci.yml"><img src="https://github.com/hong-minji/ai-usage-bar/actions/workflows/ci.yml/badge.svg" alt="빌드와 테스트"></a>
</p>

<p align="center">
  <b>한국어</b> · <a href="README.en.md">English</a>
</p>

<p align="center">
  <img src="docs/hero-ko.png" alt="AI Usage Bar — Claude, ChatGPT, Gemini, Antigravity의 남은 사용량을 Mac 메뉴바 한 줄로 보여주는 앱" width="100%">
</p>

<p align="center">
  <a href="https://github.com/hong-minji/ai-usage-bar/releases/download/v1.4.2/AIUsageBar-1.4.2-universal.zip"><b>↓ Mac용 다운로드 — v1.4.2</b></a>
  &nbsp;·&nbsp; <a href="#설치">설치</a>
  &nbsp;·&nbsp; <a href="#연결-방법">연결 방법</a>
  &nbsp;·&nbsp; <a href="https://hong-minji.github.io/ai-usage-bar/">소개 페이지</a>
  &nbsp;·&nbsp; <a href="https://github.com/hong-minji/ai-usage-bar/releases">릴리스</a>
  &nbsp;·&nbsp; <a href="https://github.com/hong-minji/ai-usage-bar/issues">문제 신고</a>
</p>

<p align="center">
  <sub>A free, open-source macOS menu bar app showing your remaining Claude / ChatGPT / Gemini / Antigravity quota in one line. <a href="README.en.md">Read in English →</a></sub>
</p>

Claude(클로드), ChatGPT(챗GPT)·Codex, Gemini(제미나이), Antigravity의 남은 사용 한도를 Mac 메뉴바에 나란히 보여주는 무료 오픈소스 앱입니다. **터미널이나 CLI 없이 Chrome 웹 로그인만으로 연결**할 수 있고, 이미 쓰고 있는 Claude Code·Codex 로그인과 agy CLI도 그대로 쓸 수 있습니다. macOS 13 이상, Apple Silicon·Intel 공용이며 앱 화면은 한국어와 영어를 지원합니다.

## 왜 AI Usage Bar인가요?

<img src="docs/screenshot.png" align="right" width="330" alt="Claude 46%, GPT 95%, Gemini 70%, agy 0%를 표시하는 메뉴바와 서비스별 5시간·주간 한도가 펼쳐진 AI Usage Bar 메뉴">

- **메뉴바 한 줄, 남은 양 기준.** 메뉴바에 “Claude 46% · GPT 95%”처럼 보입니다. 숫자는 쓴 양이 아니라 **남은 양**이라 작을수록 한도에 가깝습니다. 5시간·주간 한도가 함께 있으면 가장 적게 남은 쪽을 보여줍니다.
- **터미널 없이 웹 로그인으로 연결.** Chrome에서 Claude·ChatGPT·Gemini에 로그인되어 있으면 됩니다. CLI 설치도 API 키도 필요 없습니다.
- **Gemini 웹 한도까지.** gemini.google.com의 사용 한도와 Antigravity(agy) 코딩 할당량을 각각 보여줍니다.
- **쿠키·토큰을 꺼내지 않는 웹 연결.** 앱에 포함된 Chrome 확장은 사용량 페이지에 표시된 숫자만 읽어 이 Mac으로 전달합니다. 쿠키·비밀번호·대화 내용은 읽지 않습니다.
- **AI 호출 없이 사용량만 조회.** 모델에 프롬프트를 보내지 않습니다. 앱 자체 메모리는 테스트 Mac에서 약 30–35MB로 측정됐습니다.
- **모르는 값을 `0%`로 꾸미지 않습니다.** 조회에 실패하면 마지막 성공값과 경과 시간, 오류를 그대로 보여줍니다.
- **작고 투명합니다.** 개발자 서버·분석·광고·텔레메트리가 없습니다. 외부 라이브러리 없이 Swift와 JavaScript로만 작성했고, Xcode Command Line Tools만으로 직접 빌드할 수 있습니다.

<br clear="right">

스크린샷은 실제 앱 화면이며, 수치는 사용 시점에 따라 달라집니다. 펼친 메뉴에서는 서비스별 세부 한도와 제공되는 리셋 시각을 볼 수 있습니다.

## 설치

터미널도 Xcode·Homebrew·Node.js도 필요 없습니다.

1. **[AIUsageBar-1.4.2-universal.zip](https://github.com/hong-minji/ai-usage-bar/releases/download/v1.4.2/AIUsageBar-1.4.2-universal.zip)** 을 내려받습니다. Apple Silicon·Intel 중 고를 필요가 없습니다.
2. ZIP을 더블클릭해 압축을 풉니다. `AIUsageBar.app`, `START-HERE.txt`, `LICENSE.txt`가 들어 있습니다.
3. **앱을 응용 프로그램 폴더로 옮긴 뒤** 실행합니다. Chrome 연결 전에 설치 위치를 정해주세요.
4. 화면 위쪽 메뉴바에서 앱을 열고 **설정… → 표시 항목**에서 쓰는 서비스만 남겨둡니다. Dock 아이콘은 없습니다.
5. 아래 [연결 방법](#연결-방법) 중 맞는 쪽으로 서비스를 연결합니다.

> [!IMPORTANT]
> 초기 공개 버전이라 Apple Developer ID 서명·공증이 아직 없습니다. 첫 실행 때 macOS가 차단할 수 있으니 아래 [처음 실행할 때](#처음-실행할-때)를 먼저 읽어주세요. Windows·Linux에서는 실행되지 않습니다.

Homebrew를 쓴다면 한 줄로도 설치할 수 있습니다. 공증이 없으므로 첫 실행 승인은 똑같이 필요합니다.

```sh
brew install --cask hong-minji/tap/ai-usage-bar
```

GitHub의 **Code → Download ZIP**과 릴리스의 **Source code**는 개발용 소스입니다. 실행할 앱은 위 링크의 `AIUsageBar-…-universal.zip`입니다. 각 서비스의 로그인 도구나 Chrome은 해당 서비스를 연결할 때만 필요합니다.

### 처음 실행할 때

현재 앱은 임시 서명(ad-hoc)만 되어 있습니다. 이 저장소에서 받은 파일이고 출처를 신뢰한다면, 한 번 실행을 시도한 뒤 **시스템 설정 → 개인정보 보호 및 보안 → 그래도 열기**에서 허용할 수 있습니다. 자세한 절차는 [Apple의 공식 안내](https://support.apple.com/en-us/102445)를 참고하세요. 회사에서 관리하는 Mac에서는 허용이 제한될 수 있습니다.

Claude를 기존 로컬 로그인으로 조회할 때는 Claude Code가 자기 로그인 정보를 읽을 때와 같은 macOS 기본 도구(`security`)를 씁니다. 그래서 키체인 비밀번호 창이 뜨지 않고, 앱을 업데이트해도 다시 묻지 않습니다. 토큰은 읽기만 하며 갱신하거나 변경하지 않습니다.

## 지원 서비스

| 표시 | 측정 대상 | 터미널 없이 연결 | 기존 로컬 연결 |
|---|---|---|---|
| **Claude** | 세션·주간 사용 한도 | Chrome에서 Claude 로그인 + 확장 | Claude Code 로그인 정보 |
| **GPT** | ChatGPT의 플랜 사용 한도 | Chrome에서 ChatGPT 로그인 + 확장 | `~/.codex/auth.json`의 ChatGPT 로그인 정보 |
| **Gemini** | Gemini 웹 사용 한도 | Chrome에서 Gemini 로그인 + 확장 | Chrome 연결 사용 |
| **agy** | Antigravity 코딩 할당량 | 지원하지 않음 | `agy` CLI 설치·로그인 |

모든 퍼센트는 **사용한 양이 아니라 남은 양**입니다. Gemini 웹과 agy는 서로 별도 할당량입니다. API 과금액은 측정하지 않습니다.

**GPT 수치의 범위 (2026-11-14 확인):** GPT는 ChatGPT 설정 → 사용량의 플랜 한도를 표시하며, 별도의 빈 GPT 채팅 항목은 없습니다. 현재 Codex와 ChatGPT Work는 사용 한도를 공유합니다. OpenAI는 Plus·Pro·Business의 ChatGPT와 Codex 통합 한도를 **12월부터** 적용한다고 안내하며, Instant 채팅은 차감 대상에서 제외합니다. 따라서 모든 일반 채팅이 이미 이 숫자에 포함된다고 가정하지 않습니다. 이 앱은 사용량 페이지가 제공하는 플랜 한도를 그대로 표시하며 채팅 횟수나 별도 모델 한도를 추정하지 않습니다. 펼친 메뉴의 ‘ChatGPT 플랜 사용량 확인…’에서 수치의 적용 범위를 확인할 수 있습니다. [공식 통합 한도 안내](https://help.openai.com/en/articles/20001625-understanding-chatgpt-and-codex-usage-limits) · [현재 Work/Codex 공유 한도](https://learn.chatgpt.com/docs/agent-configuration/speed)

## 연결 방법

Claude·GPT·Gemini를 웹으로 연결하면 터미널용 도구를 따로 설치할 필요가 없습니다. 이미 로컬 도구를 쓴다면 B가 더 가볍습니다.

### A. Chrome 웹 연결 (터미널 불필요)

확장은 앱에 포함되어 있으며 Chrome 웹 스토어에는 게시되지 않았습니다. 웹 사용량 페이지는 한국어 또는 영어여야 합니다. 사용하는 Chrome 프로필에서 각 서비스에 먼저 로그인하세요.

1. 설치한 앱에서 **설정… → 웹 연결 → Chrome 연결…**을 누릅니다. 현재 앱 위치를 등록하고 확장 폴더 경로를 복사합니다.
2. 해당 Chrome 프로필에서 `chrome://extensions/`를 열고 **개발자 모드**를 켭니다.
3. **압축해제된 확장 프로그램을 로드합니다** → **⌘⇧G → 붙여넣기 → Enter** 후 폴더를 선택합니다.
4. Chrome 확장 메뉴에서 **AI 사용량 · 웹 연결**을 엽니다. 영어 Chrome에서는 **AI Usage Bar · Web Connection**으로 보입니다.
5. 사용할 **Claude 웹 연결**, **GPT 플랜 웹 연결**을 켭니다. Gemini는 자동으로 연결됩니다.
6. ‘지금 갱신’을 눌러 수치를 확인합니다. 앱에서는 연결 출처가 **Chrome 웹**으로 표시됩니다.

확장은 비활성 사용량 탭을 열어 확인한 뒤 닫습니다. 사용자가 직접 선택한 탭은 닫지 않습니다. 앱을 옮기면 **Chrome 연결…**을 다시 누르고 새 위치의 확장을 로드하세요. 연결한 확장 폴더와 앱을 유지해야 합니다.

Gemini는 확장 팝업에서 Google 계정을 이메일로 고정할 수 있습니다. 이메일을 비워두면 현재 Google 계정을 사용하며, 페이지에서 계정을 확인할 수 없으면 수치를 채택하지 않습니다.

**v1.1.1에서 업데이트했다면** 확장을 새로고침하고 Claude·ChatGPT 사이트 접근 권한을 확인하세요. 새 연결 토글은 기본적으로 꺼져 있습니다.

### B. 기존 로컬 로그인 (Claude Code · Codex · agy)

<img src="docs/settings.png" width="420" alt="Claude와 GPT를 로컬 로그인 — 앱 직접 조회로 설정한 AI Usage Bar 설정 화면">

*설정 화면 예시입니다. 공개용 이미지에는 개인 폴더 경로 대신 기본 경로를 넣었습니다.*

Claude Code 또는 Codex에 이미 로그인했다면 별도 웹 연결 없이 사용할 수 있습니다. **설치뿐 아니라 로그인까지 되어 있어야** 합니다. 이후 터미널 창을 켜 두거나 직접 명령을 반복할 필요는 없습니다. Codex는 CLI 설치 자체보다 해당 Mac의 로그인 파일 유무가 중요합니다.

**‘앱 직접 조회’란?** AI Usage Bar가 이 Mac에 저장된 기존 로그인 정보로 서비스의 남은 사용량을 요청하는 방식입니다.

- **Claude:** Claude Code의 기존 로그인 정보를 읽기만 합니다. 키체인 비밀번호를 묻지 않습니다.
- **GPT:** 이 Mac에 저장된 Codex 로그인 정보를 사용합니다. 표시 대상은 GPT 플랜 사용량입니다.
- **agy:** CLI 설치·로그인이 필요합니다. 설정의 경로 자동 탐색이 실패하면 실행 파일을 지정하세요. 사용하지 않는다면 표시 항목을 끄면 됩니다.
- 터미널이나 Claude Code·Codex를 켜둘 필요가 없고, Chrome 사용량 탭을 열거나 AI에게 질문하지 않습니다.

사진에서는 Claude와 GPT 모두 로컬 조회로 설정되어 있습니다. Gemini 웹 연결은 별도로 Chrome 확장이 필요합니다. 웹도 연결한 상태에서 로컬 계정을 사용하려면 앱 설정에서 **로컬 로그인 — 앱 직접 조회**를 고르고, **확장 팝업에서도 해당 웹 연결을 꺼야** 중복 조회가 멈춥니다.

### 연결 방식 선택

앱 설정의 Claude·GPT 연결 방식은 세 가지입니다.

| 방식 | 동작 |
|---|---|
| 자동 — 웹 연결 시 웹 사용 | 확장에서 켠 웹 연결이 있으면 웹 사용. 없으면 기존 로컬 로그인 사용 |
| Chrome 웹만 — 터미널 불필요 | 로컬 인증 정보를 조회하지 않고 Chrome 보고서만 사용 |
| 로컬 로그인 — 앱 직접 조회 | 기존 Claude Code / Codex 인증 정보 사용 |

웹 연결 오류가 나도 다른 로컬 계정으로 몰래 전환하지 않습니다. **Chrome과 로컬 앱이 서로 다른 계정일 수 있으므로 연결할 프로필을 확인하세요.** Claude·GPT 웹 연결은 선택한 Chrome 프로필의 현재 로그인 계정을 사용하며 이메일은 수집하지 않습니다. 한 Chrome 프로필에서 연결하는 것을 권장합니다.

‘자동’은 **직접 켠 웹 연결이 있으면 웹, 없으면 로컬 로그인**을 선택하는 방식입니다. 메모리가 적게 드는 쪽을 비교해 고르는 기능은 아닙니다.

## 갱신 주기와 동작

- 표시 항목은 설정에서 선택합니다. agy는 기본 숨김이며 CLI를 쓰는 사람만 켜면 됩니다.
- 앱 화면은 시스템 언어를 따라 한국어 또는 영어로 표시됩니다. **설정… → 언어**에서 직접 고를 수도 있습니다. 확장 팝업은 Chrome의 언어를 따릅니다.
- 앱은 기본 5분마다 갱신합니다. 메뉴를 여는 것만으로 추가 API 조회나 agy 실행을 하지 않습니다. 간격은 1–120분으로 설정할 수 있습니다.
- 웹 확장은 Chrome 실행 중 기본 10분마다 수치를 확인합니다. 팝업의 **웹 자동 조회**를 끄면 자동으로 사용량 탭을 열지 않으며, 필요할 때 서비스별 **지금 갱신**을 누르면 됩니다. 진행 중이던 조회는 마무리됩니다. 수동 모드에서는 이전 값이 남고 오래되면 경과 시간이 표시됩니다.
- 실패를 `0%`로 표시하지 않습니다. 이전 성공값이 있으면 경과 시간과 오류를 표시합니다.
- 사용량 확인용 요청만 하며 모델에 프롬프트를 보내지 않습니다.

### 메모리와 토큰을 아끼려면

- **Claude·GPT에 이미 로컬 로그인이 있다면:** 앱 설정에서 **로컬 로그인 — 앱 직접 조회**를 선택하세요. 이 방식은 기존 로그인으로 사용량 API를 조회하며 Claude Code·Codex AI 프로세스나 Chrome 사용량 탭을 띄우지 않습니다. 확장 팝업에서도 해당 웹 연결을 꺼야 중복 웹 조회가 멈춥니다.
- **터미널을 사용하지 않는다면:** 앱을 다운로드하고 Chrome 웹 연결을 사용하세요. 조회를 줄이고 싶으면 확장의 **웹 자동 조회**를 끄고 필요할 때만 **지금 갱신**을 누르세요. 별도 CLI 설치는 필요 없습니다.
- **agy를 쓰지 않는다면:** 표시 항목에서 끄세요. 켜진 경우에만 조회할 때 CLI가 잠깐 실행됩니다. 실제 `/quota` 검증에서 입력·출력·생각 토큰과 턴 수는 모두 0이었습니다.
- 앱의 갱신 간격을 늘리면 로컬 API·agy 조회 횟수도 줄어듭니다. 확장 자동 조회 간격은 별도로 10분입니다.

메모리 절약을 위해 큰 Codex 세션 로그는 최근 파일의 끝부분만 제한적으로 읽고, 웹페이지 감시는 보고서 수신 후 종료하며 응답 대기 중 중복 전송을 막습니다. 앞에서 말한 30–35MB는 2026-11-14 테스트 Mac에서 실행 중인 v1.3.0 앱 프로세스(RSS)를 두 차례 측정한 값입니다. 최대 사용량이나 모든 환경의 사용량을 뜻하지 않으며, 웹 연결에 쓰는 Chrome과 agy 조회 프로세스의 메모리는 포함하지 않습니다.

## 다른 도구와 비교

AI 사용량을 보여주는 도구는 이미 여럿 있습니다. 고르기 쉽도록 성격이 다른 대표 도구 두 가지와 나란히 놓았습니다. 다른 프로젝트의 내용은 각 README 기준이며 2026-11-16에 확인했습니다.

| | **AI Usage Bar** | [CodexBar](https://github.com/steipete/CodexBar) | [ccusage](https://github.com/ryoppippi/ccusage) |
|---|---|---|---|
| 형태 | Mac 메뉴바 앱 | Mac 메뉴바 앱 (Linux 지원) | 터미널 CLI |
| 보여주는 것 | 구독 플랜의 남은 한도, 서비스 4개 | 100개가 넘는 서비스의 한도·크레딧·비용 | 코딩 에이전트 CLI의 토큰 사용량과 비용 |
| 잘 맞는 사람 | 웹에서 AI를 쓰는 사람, 가볍게 한도만 보고 싶은 사람 | 코딩 에이전트를 여러 개 쓰는 개발자 | Claude Code·Codex 등 CLI 사용자 |
| 웹 로그인 연결 | Chrome 확장이 사용량 페이지의 숫자만 읽음 | 브라우저 쿠키 가져오기 (선택 사항) | 해당 없음 |
| Gemini | gemini.google.com 웹 한도 | Gemini CLI 로그인 기반 할당량 | 해당 없음 |
| 지원 macOS | 13 이상 | 14 이상 | 해당 없음 |

- 코딩 에이전트 여러 개와 API 크레딧까지 한곳에서 보고 싶다면 **CodexBar**가 더 맞습니다. Homebrew 설치와 자동 업데이트도 지원합니다.
- 토큰 사용량과 비용을 날짜·세션별로 분석하고 싶다면 **ccusage**가 맞습니다.
- 터미널을 쓰지 않거나, Claude·ChatGPT·Gemini 구독의 남은 한도만 한국어 화면으로 가볍게 보고 싶다면 **AI Usage Bar**를 써보세요.

## 개인정보와 접근 범위

- 개발자 서버, 분석 도구, 광고, 텔레메트리가 없습니다. 사용량 요청은 해당 서비스 제공자에게 갑니다.
- Claude·Codex 인증 정보는 읽기만 하며, 앱이 토큰을 갱신하거나 별도 파일에 저장하지 않습니다.
- 확장은 `claude.ai`, `chatgpt.com`, `gemini.google.com` 접근 권한을 사용합니다. Claude·Codex의 사용량 설정 영역과 Gemini 사용량 페이지에서만 수치를 읽습니다. 쿠키·비밀번호·인증 토큰을 추출하지 않으며 대화 원문을 전송하지 않습니다.
- Claude·GPT 웹 보고서는 서비스 이름, 고정된 사용량 URL, 시각, 사용 퍼센트와 한도 라벨만 저장합니다. 이메일·사용자명·페이지 원문은 저장하지 않습니다.
- 로컬 캐시에는 사용량, 라벨, 플랜, 시각이 저장됩니다. Gemini 연결 캐시에는 확인한 이메일, 페이지 URL, 연결 상태도 포함되며 파일 권한은 소유자 전용(`0600`)으로 설정합니다.
- 확장 팝업에 지정한 이메일과 연결 상태는 Chrome 확장 로컬 저장소에도 남습니다. 확장을 삭제하면 해당 저장소도 제거됩니다.

서비스 제공자가 만든 공식 앱이 아닙니다. 서비스의 인증 방식·응답·웹 페이지가 바뀌면 연결이나 수치 읽기가 중단될 수 있습니다.

## 문제가 생겼나요?

| 증상 | 확인할 것 |
|---|---|
| 앱을 열었는데 창이 없음 | 화면 위쪽 메뉴바를 확인하세요. Dock 아이콘과 일반 앱 창은 없습니다. |
| macOS에서 실행 차단 | 위의 [처음 실행할 때](#처음-실행할-때)와 Apple 공식 안내를 확인하세요. |
| Claude 로그인 정보 없음 | Chrome 웹 연결을 켜거나 기존 Claude Code 로그인을 확인하세요. |
| GPT 로그인 정보 없음 | Chrome 웹 연결을 켜거나 이 Mac의 기존 Codex 로그인을 확인하세요. |
| GPT에 `–` 표시 | 아직 플랜 사용량을 읽지 못한 상태입니다. Chrome 연결 또는 기존 Codex 로그인을 확인하세요. |
| 웹 연결 수치가 없음 | 확장 새로고침·사이트 접근 권한·서비스 로그인·연결 토글을 확인하세요. |
| Gemini에서 메뉴바 앱 연결 필요 | 현재 설치된 앱의 **Chrome 연결…**을 다시 누르고 확장을 새로고침하세요. |
| Gemini가 오래된 값만 표시 | Chrome 로그인·실행 여부와 확장 팝업의 **지금 갱신** 결과를 확인하세요. |
| 안 쓰는 서비스에서 오류 | **설정… → 표시 항목**에서 해당 서비스를 끄세요. |
| Antigravity 조회 실패 | `agy` 로그인과 실행 파일 경로를 확인하세요. |

해결되지 않으면 [이슈](https://github.com/hong-minji/ai-usage-bar/issues/new/choose)에 앱 버전, macOS 버전, Mac 종류, 문제 서비스와 재현 절차를 알려주세요. 이메일·토큰·인증 파일·개인 대화는 올리지 마세요.

## AI에게 설치를 맡기려면

**일반 웹 채팅에서도 설치 방법을 물어볼 수 있습니다. 다만 내 Mac에 직접 설치하려면, 이 Mac에서 파일을 다루고 명령을 실행할 수 있는 AI 환경과 권한이 필요합니다. 데스크톱 앱에 입력한다는 것만으로 자동 설치되는 것은 아닙니다.** AI 없이도 위의 [설치](#설치)대로 직접 설치할 수 있습니다.

<details>
<summary>AI 환경별로 가능한 도움과 요청문 보기</summary>

| AI를 사용하는 환경 | 가능한 도움 |
|---|---|
| 내 Mac 연결이 없는 일반 ChatGPT·Claude 웹 채팅 / 데스크톱 채팅 | README를 읽고 단계별 안내. 다운로드·앱 이동·실행은 사용자가 진행 |
| 내 Mac에서 실행하는 Codex·Claude Code의 터미널 또는 데스크톱 로컬 작업 세션 | 허용된 범위에서 다운로드·압축 해제·앱 이동 등 설치 작업 수행 가능 |
| Work·Cowork 등 파일 접근이 있는 작업 환경 | 로컬/클라우드 실행 위치와 연결한 도구·폴더 권한에 따라 가능 범위가 다름. 파일 접근만으로 Mac 앱 설치 전체를 보장하지 않음 |

**직접 설치를 맡기려면 ‘이 컴퓨터 / 로컬’에서 실행하는 세션인지 확인하세요.** 클라우드 작업 환경에 설치하는 것은 내 Mac에 설치하는 것과 다릅니다. 기능 이름과 제공 여부는 앱 버전·계정에 따라 달라질 수 있습니다. [Codex 로컬 실행 안내](https://learn.chatgpt.com/docs/environments/modes) · [Claude Code 실행 환경](https://code.claude.com/docs/en/overview) · [Claude Cowork 권한 안내](https://support.claude.com/en/articles/13345190-get-started-with-claude-cowork)

아래 저장소 주소와 요청문을 함께 보내세요. README에 다운로드와 연결 방법이 정리되어 있습니다.

```text
https://github.com/hong-minji/ai-usage-bar

이 앱을 내 Mac에 설치하고 싶어. README를 읽어줘.
먼저 이 대화에서 내 Mac의 파일을 다루고 명령을 실행할 수 있는지 확인해줘.
가능하면 최신 릴리스의 앱 ZIP으로 설치하고 내가 쓰는 AI 서비스만 연결해줘.
직접 작업할 수 없다면 내가 따라 할 다운로드·설치 순서를 한 단계씩 안내해줘.
로그인, macOS 실행 승인, Chrome 확장 설치 중 내가 해야 하는 단계는 알려줘.
마지막에 메뉴바 표시와 사용량 갱신을 실제로 확인할 수 있는 방법을 안내해줘.
```

로그인이나 macOS 보안 승인 등은 사용자가 직접 진행해야 할 수 있습니다. 비밀번호나 인증 토큰을 채팅에 붙여 넣을 필요는 없습니다. 설치를 AI에게 맡기는 대화는 해당 AI의 한도·토큰을 사용할 수 있습니다.

</details>

## 업데이트와 삭제

**업데이트:** 메뉴바에서 기존 앱을 종료 → [릴리스](https://github.com/hong-minji/ai-usage-bar/releases)에서 새 ZIP 다운로드 → 같은 응용 프로그램 위치의 앱 교체 → 다시 실행합니다. 자동 업데이트는 없습니다. Homebrew로 설치했다면 앱을 종료한 뒤 `brew upgrade --cask ai-usage-bar`를 실행하세요. 웹 확장은 `chrome://extensions/`에서 새로고침(↻)하세요. 앱 위치가 바뀌었다면 Chrome 연결을 다시 하고 로그인 시 자동 실행도 껐다 켜세요.

**삭제:** 설정에서 **로그인 시 자동 실행**을 끄고 종료한 뒤 앱을 휴지통으로 옮깁니다. 웹 연결을 했다면 Chrome 확장과 아래 등록 파일도 삭제하세요. 기록을 지우려면 아래 캐시 폴더를, 설정까지 지우려면 환경설정 파일도 삭제합니다.

```text
연결 등록: ~/Library/Application Support/Google/Chrome/NativeMessagingHosts/com.local.ai_usage_bar.gemini.json
사용량 캐시: ~/Library/Application Support/AIUsageBar/
앱 설정: ~/Library/Preferences/com.local.ai-usage-bar.plist
자동 실행: ~/Library/LaunchAgents/com.local.ai-usage-bar.plist
```

자동 실행 파일은 설정에서 기능을 끄면 삭제됩니다. 개발용 설치 스크립트를 사용했다면 해당 스크립트가 등록한 다른 브라우저의 Native Messaging 파일도 삭제하세요.

## 알려진 한계

숨기지 않고 적어 둡니다.

- Apple Developer ID 서명·공증이 없어 첫 실행 때 직접 허용해야 합니다.
- 자동 업데이트가 없습니다. 새 버전은 릴리스에서 직접 받거나 Homebrew로 올립니다.
- 웹 연결 확장은 Chrome 웹 스토어에 없어 개발자 모드로 직접 추가해야 하고, 사용량 페이지가 한국어 또는 영어여야 합니다.
- 앱 화면은 한국어와 영어만 지원합니다.
- macOS 13 및 모든 Mac 기종에서 실제 설치·실행을 검증한 것은 아닙니다.

개선 제안이나 지원했으면 하는 서비스가 있다면 [이슈](https://github.com/hong-minji/ai-usage-bar/issues)로 알려주세요.

## 개발 및 검증

소스로 빌드하려면 Xcode Command Line Tools가 필요합니다. `xcode-select --install`로 설치를 완료한 뒤 실행하세요.

```sh
git clone https://github.com/hong-minji/ai-usage-bar.git
cd ai-usage-bar
./build.sh
open build/AIUsageBar.app
```

```sh
./build.sh test                       # Swift 검사
node --test ChromeExtension/*tests.cjs # 확장 검사 (Node.js 필요)
./package.sh                         # 두 아키텍처 빌드 + ZIP + SHA-256
./build/AIUsageBar.app/Contents/MacOS/AIUsageBar --once # 실제 연결 1회 조회
```

`v1.4.2`에서 Swift 검사 209개와 확장 테스트 52개, 통합 빌드, ZIP 압축 해제·서명 검증을 통과했습니다. 실제 연결 검증 범위는 릴리스 노트에 기록합니다. GPT는 제공되는 플랜 사용량을 표시하며 별도 채팅 횟수를 추정하지 않습니다.

릴리스의 ZIP과 `.sha256` 파일을 같은 폴더에 저장하면 터미널에서 파일 무결성을 확인할 수 있습니다.

```sh
shasum -a 256 -c AIUsageBar-1.4.2-universal.zip.sha256
```

쓰는 서비스를 직접 추가하고 싶다면 [개발·기여 가이드](CONTRIBUTING.md)에 순서가 정리되어 있습니다. · [Chrome 확장](ChromeExtension/) · [릴리스 노트](docs/releases/v1.4.2.md)

## 도움이 됐다면

이 앱이 쓸 만했다면 저장소에 ⭐ Star를 눌러 주세요. 같은 불편을 겪는 사람이 이 앱을 찾는 데 도움이 됩니다.

## 라이선스

[MIT](LICENSE). 무료로 사용·수정·재배포할 수 있습니다. 각 서비스의 계정·구독은 별도로 필요합니다. Anthropic, OpenAI, Google과 제휴하거나 이들의 승인을 받은 프로젝트가 아닙니다.

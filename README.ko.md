<div align="center">

# ClipVeil

**Mac 밖으로 나가는 것에 베일을.**

클립보드, 스크린샷, `.env` 파일, 그리고 지금 열려는 링크까지.
Mac 밖으로 새어 나가는 시크릿과 개인정보를 잡아내는 프라이버시 우선 macOS 메뉴바 앱입니다.
모든 처리는 내 Mac 안에서만 일어납니다. 서버도, 계정도, 텔레메트리도 없습니다.

![CI](https://github.com/torch-ray/ClipVeil/actions/workflows/ci.yml/badge.svg)
![macOS 26+](https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)
![Status: early development](https://img.shields.io/badge/status-early%20development-orange)

[English](README.md) · 한국어

</div>

> [!NOTE]
> ClipVeil은 아직 초기 개발 단계라 설치할 수 있는 빌드가 없습니다.
> 무엇을 어떤 순서로 만드는지는 [로드맵](docs/ROADMAP.md)에서 볼 수 있습니다.

## 왜 필요한가

- 스택 트레이스를 ChatGPT에 붙여넣었는데, 그 안에 API 키도 같이 들어가 있었다.
- 팀원에게 보낸 스크린샷 구석에 고객 전화번호가 찍혀 있었다.
- `~/projects` 아래 `.env` 파일들이 몇 년째 평문으로 굴러다니고 있다.
- QR 코드를 찍었더니 `paypal.com`이 아니라 `paypa1.com`이 열렸다.

ClipVeil은 이런 실수와 나 사이에 서 있고, 그러기 위해 데이터를 어디에도 보내지 않습니다.

## 기능

ClipVeil은 네 개의 모듈로 된 메뉴바 앱 하나입니다. 모듈마다 따로 켜고 끌 수 있습니다.

### 🔑 Prompt Veil: AI 채팅에 들어가기 전에 시크릿 마스킹

복사한 텍스트에서 API 키, 토큰, 이메일, 이름, 직접 등록한 사내 코드명을 찾아 타입이 붙은 가명으로 바꿉니다. AI의 답변을 다시 복사하면 원래 값으로 되돌려 줍니다.

```text
내가 복사:      curl -H "Authorization: Bearer ghp_••••••••" https://build.acme-internal.io  # ask jane@acme.com
AI가 보는 것:   curl -H "Authorization: Bearer API_KEY_1" https://HOST_1  # ask EMAIL_1
다시 붙여넣기:  AI가 고쳐 준 코드, API_KEY_1 / HOST_1 / EMAIL_1은 실제 값으로 복원
```

- 주요 키 형식(AWS, GitHub, Slack, Stripe, OpenAI, Anthropic, Google, JWT, PEM 개인키 등), 고엔트로피 문자열, 이메일, 전화번호, 카드번호(Luhn 검증), 주민등록번호(생년월일 검증) 기본 탐지
- 항상 가릴 회사명·코드명·사람 이름을 직접 등록하는 사전
- Apple 온디바이스 Foundation Models를 쓰는 AI 보조 탐지(선택): 정규식으로는 못 잡는 이름과 코드명까지
- 가명 ↔ 원본 매핑은 세션 동안 메모리에만 있고, 평문으로 디스크에 쓰지 않음

### 🖼 Shot Veil: 스크린샷 자동 가리기

스크린샷을 찍으면 온디바이스 OCR(Apple Vision, 한국어·영어)로 읽어서 계좌번호, 전화번호, 토큰, 이메일을 찾고, 클릭 한 번으로 가려 줍니다.

- 스크린샷 파일과 클립보드로 바로 복사한 스크린샷 모두 지원
- 기본값은 단색 가리기. 블러와 모자이크는 [복원되는 경우가 있기 때문](https://github.com/BishopFox/unredacter)
- 저장 전에 박스를 하나씩 켜고 끌 수 있고, 내보낼 때 메타데이터 제거

### 🔐 Env Vault: `.env`에 Touch ID 걸기

프로젝트 안의 평문 `.env`와 API 키를 찾아서, 키가 Secure Enclave에 있는 금고로 옮깁니다. 시크릿은 Touch ID를 통과한 뒤, 필요한 프로세스에만 주입됩니다.

```bash
clipveil run -- npm run dev    # Touch ID → 시크릿은 이 프로세스의 환경 변수에만 존재
```

- 금고 키는 칩 밖으로 나가지 않는 Secure Enclave 키로 감싸서 보관
- `clipveil` CLI는 XPC로 앱과 통신하고, 앱은 CLI의 코드 서명을 확인
- `clipveil scan`으로 폴더 안이나 커밋 직전의 평문 시크릿 탐지

### 🛡 Link Guard: 열기 전에 링크와 QR 검사

Safari, 클립보드, 이미지 속 QR 코드에서 온 링크를 열기 전에 검사해서, 비슷하게 생긴 도메인과 수상한 리다이렉트를 경고합니다.

- 타이포스쿼팅(`paypa1.com`), 동형 문자(키릴 문자 `а`를 쓴 `аpple.com`), 서브도메인에 브랜드 끼워넣기(`paypal.com.secure-login.xyz`), `user@host` 형태의 URL 속임수
- 단축 URL은 "목적지 알 수 없음"으로 표시하고, 리다이렉트 파라미터(`?url=…`) 속에 숨은 주소는 꺼내서 함께 검사
- 완전 오프라인: 판단은 링크 문자열만으로 하기 때문에, 검사했다는 사실이 링크 주인에게 전달되지 않음

## 프라이버시

- **온디바이스 전용.** 탐지는 규칙과 검증 로직, Apple Vision, Apple의 온디바이스 언어 모델로만 합니다. ClipVeil에는 데이터를 보낼 서버 자체가 없습니다.
- **텔레메트리 없음.** 분석 도구도, 외부로 보내는 크래시 리포트도, 계정도 없습니다.
- **시크릿은 시크릿으로.** 마스킹 매핑은 메모리에만 있고, 금고 내용은 이 Mac의 Secure Enclave만 풀 수 있는 키로 암호화됩니다.
- **네트워크를 전혀 쓰지 않음.** ClipVeil은 인터넷에 접속하지 않습니다. 서버에도, 링크 검사를 위해서도, 업데이트 확인을 위해서도요. 새 버전은 Homebrew나 GitHub Releases로 받습니다. 앱이 [네트워크 권한 없이 샌드박스](docs/notes/app-sandbox.md) 안에서 실행되기 때문에, macOS가 접속을 직접 막습니다.
- **오픈소스**라서 위 내용을 직접 확인할 수 있습니다.

## 요구 사항

- macOS 26 Tahoe 이상
- AI 보조 탐지를 쓰려면 Apple Intelligence를 켠 Apple silicon Mac (나머지 기능은 없어도 동작)
- Env Vault용 Touch ID 또는 Mac 암호

## 설치

첫 릴리스(v0.1)와 함께 제공 예정입니다. 계획은 이렇습니다.

```bash
brew install --cask torch-ray/tap/clipveil
```

또는 [GitHub Releases](https://github.com/torch-ray/ClipVeil/releases)에서 노터라이즈된 DMG를 받으면 됩니다.

## 소스에서 빌드

Xcode 27 이상이 필요합니다.

```bash
git clone https://github.com/torch-ray/ClipVeil.git
cd ClipVeil
cp Config/Signing.local.xcconfig.example Config/Signing.local.xcconfig
```

`Config/Signing.local.xcconfig`(git에서 제외됨)에 내 Apple 개발자 팀 ID를 넣은 뒤, 프로젝트를 열고 `ClipVeil` 스킴을 실행하면 됩니다.

```bash
open ClipVeil.xcodeproj
```

Xcode에서 ⌘U를 누르면 앱과 패키지 테스트가 모두 실행됩니다. 터미널에서는 `make`로 CI와 똑같이 돌릴 수 있습니다.

```bash
make check     # 린트, 테스트, 빌드를 CI와 똑같이
make test      # 앱과 패키지 테스트 전체
make format    # swift-format으로 포맷 정리
```

### 구조

```text
ClipVeil/
├── App/                      # SwiftUI 메뉴바 앱
│   ├── Models/               # 값 타입 모델 (예: VeilModule)
│   ├── State/                # 관찰 가능한 앱 상태 (예: ModuleSettings)
│   ├── Components/           # 재사용하는 작은 뷰
│   ├── Features/             # 화면: 메뉴바, 설정
│   └── Support/              # 빌드 정보와 상수
├── AppTests/                 # Swift Testing 앱 단위 테스트
├── CLI/                      # `clipveil` 명령, ClipVeil.app/Contents/Helpers에 포함
├── Config/                   # 빌드 설정(.xcconfig)과 내 로컬 서명 설정
├── Packages/
│   ├── ClipVeilCore/         # 탐지기, 가명 세션, URL 분석 (순수 Swift, 테스트 용이)
│   └── ClipVeilVault/        # CryptoKit + Secure Enclave 금고
├── Extensions/
│   └── SafariLinkGuard/      # Safari 웹 확장 (M5)
└── docs/
    └── ROADMAP.md
```

## 로드맵

| 마일스톤 | 내용 |
| --- | --- |
| M0 | 프로젝트 뼈대, CI, 기술 스파이크 |
| M1 | 탐지 엔진 (`ClipVeilCore`) |
| M2 · v0.1 | **Prompt Veil**, 첫 공개 릴리스 |
| M3 · v0.2 | **Shot Veil** |
| M4 · v0.3 | **Env Vault** + `clipveil` CLI |
| M5 · v0.4 | **Link Guard** + Safari 확장 |
| M6 · v1.0 | 다듬기, 위협 모델, 현지화 |
| M7 | iPhone 컴패니언 앱: 카메라 QR 스캐너, 공유 시트 |

세부 내용, 설계 메모, 미결정 사항은 [docs/ROADMAP.md](docs/ROADMAP.md)에 있습니다(영어).

## 기여

아직 초기라서 지금은 아이디어와 버그 제보가 가장 큰 도움이 됩니다. 이슈를 열어 주세요.

보안 문제를 발견했다면 공개 이슈 대신 GitHub의 비공개 취약점 제보(**Security** 탭)로 알려 주세요.

## 라이선스

[MIT](LICENSE) © 2026 WooSeok Suh

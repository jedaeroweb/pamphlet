# Pamphlet – 무료 홍보·소개·랜딩 페이지 템플릿 (Ruby on Rails 8)

![Rails](https://img.shields.io/badge/Rails-8.1-red)
![Ruby](https://img.shields.io/badge/Ruby-3.3-red)
![Bootstrap](https://img.shields.io/badge/Bootstrap-5.3-purple)
[![License](https://img.shields.io/badge/License-MIT-green)](license.txt)
[![Template](https://img.shields.io/badge/Use%20this-Template-blue)](https://github.com/jedaeroweb/pamphlet/generate)

**회사·매장·분양·행사 소개 사이트를 관리자 화면까지 갖춘 상태로 바로 시작하세요.**
소개, 사진첩, 블로그, 공지사항, 문의 접수가 들어 있는 오픈소스 홈페이지 템플릿입니다. 상업적으로도 무료로 쓸 수 있습니다.

> A free, open-source brochure / landing page website template built with Ruby on Rails 8, Hotwire and Bootstrap 5. Includes an admin panel, blog, gallery, notices and a contact form. [English summary ↓](#english)

### 👉 [데모 보기](https://pamphlet.jedaeroweb.co.kr) · [관리자 데모](https://pamphlet.jedaeroweb.co.kr/admin) · [이 템플릿으로 시작하기](https://github.com/jedaeroweb/pamphlet/generate)

관리자 데모 계정: `admin@jedaeroweb.co.kr` / `a12345`

[![Pamphlet 홈페이지 템플릿 첫 화면](docs/images/home.png)](https://pamphlet.jedaeroweb.co.kr)

| 문의 접수 | 관리자 화면 |
| --- | --- |
| ![문의 접수 화면](docs/images/contact.png) | ![사진첩 관리자 화면](docs/images/admin.png) |

## 이런 분께 맞습니다

- 회사, 매장, 단체를 소개할 홈페이지가 필요한 분
- 부동산 분양, 행사, 상품 홍보용 랜딩 페이지에서 **상담 문의**를 받고 싶은 분
- 고객에게 납품할 소규모 사이트의 출발점이 필요한 개발자
- Rails 8 + Hotwire로 만든 실제 예제를 보고 싶은 분

## 주요 기능

**방문자 화면**
- 소개, 약력(연혁), 찾아오시는 길(구글 지도, 네이버·카카오 지도 링크)
- 카테고리별 사진첩과 블로그, 공지사항
- 회원가입 없이 남기는 문의 폼과 개인정보 수집 동의
- 모바일 대응, 라이트/다크 테마

**관리자 화면**
- 블로그, 사진첩, 약력, 공지사항 작성·수정·삭제
- 스위치 하나로 글 보임/숨김 전환
- 접수된 문의와 고객(회원) 관리

**검색 노출(SEO)**
- 페이지별 제목·설명, canonical, Open Graph, Twitter 카드
- JSON-LD 구조화 데이터, `sitemap.xml`, RSS 피드, `robots.txt`

**보안**
- Rails 8 방식의 기본 인증(Devise 없음), 로그인 시도 횟수 제한
- 운영 환경의 문의 폼에 Cloudflare Turnstile 스팸 방지

## 빠른 시작

**필요한 것:** Ruby 3.3, Node.js와 Yarn, ImageMagick(개발 헤더 포함), SQLite 3

```bash
git clone https://github.com/jedaeroweb/pamphlet.git
cd pamphlet

bundle config set --local without production   # MySQL 등 운영용 gem 제외
bundle install
yarn install

bin/rails db:create db:migrate db:seed
bin/dev
```

- 사이트: http://localhost:3000
- 관리자: http://localhost:3000/admin (`admin@jedaeroweb.co.kr` / `a12345`)

`bin/dev`는 웹 서버와 CSS 빌드를 함께 실행합니다. `bin/rails server`만 쓰려면 먼저 `yarn build:css`를 실행하세요.

테스트 실행: `bin/rails test`

### 데모 모드

`.env`에 `DEMO=true`를 넣고([`.env.example`](.env.example) 참고) 서버를 재시작하면 회원(`/users/login`)과 관리자(`/admins/login`) 로그인 폼이 채워져 로그인 버튼만 누르면 됩니다.
기본값은 샘플 계정이며 `DEMO_USER_LOGIN`, `DEMO_USER_PASSWORD`, `DEMO_ADMIN_LOGIN`, `DEMO_ADMIN_PASSWORD`로 바꿀 수 있습니다. 글 등록·수정·삭제는 모두 되고, 로그인이 막히지 않도록 체험용 계정 자체만 수정·탈퇴·삭제할 수 없습니다.

데모 모드에서는 다음도 달라집니다.

- 처음 연 화면에 안내 팝업이 뜹니다. "하루 동안 보지 않기"를 체크하고 닫으면 24시간 동안 뜨지 않습니다.
- 검색·공유 정보(제목, 설명, 키워드, RSS)가 분양 내용 대신 "무료로 분양·팜플렛 페이지를 만들 수 있다"는 안내로 나옵니다. 문구는 `config/locales/pages.*.yml`의 `demo`에 있습니다.

> ⚠️ 비밀번호가 누구에게나 보이므로 실제 회원 정보가 있는 서버에서는 켜지 마세요.

## 내 사이트로 바꾸기

| 바꿀 내용 | 파일 |
| --- | --- |
| 사이트 이름, 전화번호, 검색용 설명 | `config/locales/ko.yml` |
| 로고, 메뉴 | `app/views/layouts/_header.html.erb` |
| 첫 화면 소개 문구 | `app/views/intro/_index.html.erb` |
| 주소, 지도 | `app/views/locations/index.html.erb` |
| 개인정보처리방침 | `app/views/home/_privacy_content.html.erb` |
| 색상, 디자인 | `app/assets/stylesheets/front.scss` |
| 초기 데이터, 관리자 계정 | `db/seeds.rb` |
| 아이콘, 앱 이름 | `public/` |

화면 문구는 한국어입니다. 영어·일본어·중국어 로케일 파일도 있지만 대부분 아직 번역되지 않았습니다.

## 운영 배포 전 확인

- [ ] **기본 관리자 계정의 이메일과 비밀번호를 변경**하세요. 이 문서에 공개된 값입니다.
- [ ] `app/views/layouts/_ad.html.erb`의 **Google AdSense 코드를 본인 것으로 바꾸거나 삭제**하세요.
- [ ] `pamphlet.jedaeroweb.co.kr` 도메인을 본인 도메인으로 바꾸세요. (`config/environments/production.rb`, `config/sitemap.rb`, `config/locales/`, `public/robots.txt`)
- [ ] 비밀번호 재설정 메일을 쓰려면 SMTP를 설정하세요.
- [ ] 아래 환경 변수를 설정하세요.

| 환경 변수 | 용도 |
| --- | --- |
| `SECRET_KEY_BASE` | Rails 비밀 키 |
| `DEMO` | `true`이면 로그인 폼을 채우고 안내 팝업과 데모용 검색 정보를 씁니다 ([데모 모드](#데모-모드)) |
| `TURNSTILE_SITE_KEY`, `TURNSTILE_SECRET_KEY` | 문의 폼 스팸 방지. 없으면 운영 환경에서 문의가 접수되지 않습니다 |
| `FOG_PROVIDER`, `FOG_DIRECTORY`, `AZURE_STORAGE_ACCOUNT_NAME`, `AZURE_STORAGE_ACCESS_KEY` | 업로드 이미지와 에셋을 저장할 Azure Blob Storage |

운영 설정은 Azure Blob Storage를 기준으로 되어 있습니다. 다른 저장소를 쓰려면 `config/environments/production.rb`의 `asset_host`와 `config/initializers/`의 `carrierwave.rb`, `asset_sync.rb`를 수정하세요. Capistrano 배포 설정은 `config/deploy.rb`에 있습니다.

## 기술 스택

Ruby on Rails 8.1 · Hotwire(Turbo, Stimulus) · Importmap · Bootstrap 5.3 · Sass · SQLite(기본) · CarrierWave · CanCanCan · Kaminari

## English

**Pamphlet** is a free Rails 8 template for brochure websites and landing pages: company introductions, real estate, events and small businesses.

- **Public site:** intro, history, location map, gallery, blog, notices, contact form, dark mode, responsive layout
- **Admin panel:** manage content, show or hide posts, review inquiries and customers
- **SEO:** meta tags, Open Graph, JSON-LD, sitemap, RSS
- **Stack:** Rails 8.1, Hotwire, Bootstrap 5.3, SQLite

[Live demo](https://pamphlet.jedaeroweb.co.kr) · [Use this template](https://github.com/jedaeroweb/pamphlet/generate)

To run it locally, follow the commands in [빠른 시작](#빠른-시작). The interface text is in Korean; edit the views and `config/locales/` to change it. Before deploying, change the default admin account and replace or remove the AdSense code in `app/views/layouts/_ad.html.erb`.

## 참여와 문의

버그 제보와 제안은 [Issues](https://github.com/jedaeroweb/pamphlet/issues)에 남겨 주세요. Pull Request도 환영합니다.
도움이 되었다면 ⭐ **Star**를 눌러 주세요. 다른 분들이 이 프로젝트를 찾는 데 도움이 됩니다.

## 라이선스

[MIT License](license.txt). 개인·상업적 용도 모두 자유롭게 사용하고 수정할 수 있습니다.

만든 곳: [제대로웹(Jedaeroweb)](https://www.jedaeroweb.co.kr)

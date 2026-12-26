# 데모 사이트 공지사항 3개. db/seeds.rb 와 `bin/rails demo:notices` 가 함께 쓴다.
# 공지에는 설명 칸이 없어 본문 첫 문단이 검색 설명이 된다 (160자까지). 소제목은 h1 으로 쓴다 (화면에는 h2)
module PromoNotices
  POSTS = [
    {
      title: '무료 홈페이지 템플릿 Pamphlet 데모 이용 안내',
      content: <<~HTML
        <div>무료 홈페이지 템플릿 Pamphlet의 데모 사이트입니다. 분양 홈페이지, 회사 소개, 매장 홍보 페이지에 쓸 수 있는 화면과 관리자 기능을 가입 없이 체험할 수 있습니다.</div>
        <h1>체험할 수 있는 것</h1>
        <ul>
        <li>소개, 찾아오는 길, 약력, 사진첩, 블로그, 공지사항 보기</li>
        <li><a href="/contacts/new">상담 문의</a> 남기기</li>
        <li><a href="/admins/login">관리자 화면</a>에서 글과 사진 올리기, 고치기, 숨기기, 지우기</li>
        </ul>
        <div>관리자 로그인 화면에는 체험용 계정이 채워져 있어 로그인 버튼만 누르면 됩니다.</div>
        <h1>꼭 지켜 주세요</h1>
        <ul>
        <li><strong>실제 개인정보를 쓰지 마세요.</strong> 체험용 관리자 계정은 누구나 쓸 수 있어, 남긴 문의를 다른 방문자도 볼 수 있습니다.</li>
        <li>중요한 글이나 사진을 보관하지 마세요. 다른 방문자가 고치거나 지울 수 있고, 데모 내용은 예고 없이 초기화될 수 있습니다.</li>
        </ul>
        <h1>분양 내용은 예시입니다</h1>
        <div>화면에 나오는 분양가, 수익률, 사진은 화면 구성을 보여주기 위한 예시이며, 실제 분양이나 투자 권유가 아닙니다.</div>
        <div>처음 오셨다면 <a href="/blogs">블로그의 사용 안내</a>부터 읽어 보세요.</div>
      HTML
    },
    {
      title: '무료 홈페이지 템플릿, 상업적으로 써도 되나요?',
      content: <<~HTML
        <div>네, Pamphlet은 회사 홈페이지, 분양 홈페이지, 고객 납품용으로도 무료로 쓸 수 있습니다. MIT 라이선스로 공개한 오픈소스 홈페이지 템플릿이며, 자주 묻는 이용 조건을 정리했습니다.</div>
        <h1>할 수 있는 것</h1>
        <ul>
        <li>개인, 회사, 단체 홈페이지로 사용하기</li>
        <li>디자인과 기능을 원하는 대로 고치기</li>
        <li>고객에게 만들어 주는 유료 작업에 활용하기</li>
        </ul>
        <h1>지켜야 할 것</h1>
        <div>소스 코드를 복사하거나 배포할 때는 저작권 표시와 라이선스 문구를 함께 남겨야 합니다. 프로그램은 별도의 보증 없이 제공됩니다. 정확한 조건은 <a href="https://github.com/jedaeroweb/pamphlet/blob/main/license.txt">라이선스 원문</a>을 확인하세요.</div>
        <h1>따로 준비할 것</h1>
        <ul>
        <li>서버와 도메인: 이용하는 업체에 따라 비용이 듭니다.</li>
        <li>사진과 문구: 데모의 예시 대신 직접 만들었거나 사용 허락을 받은 것을 쓰세요.</li>
        <li>설치할 사람: Ruby on Rails를 다뤄본 개발자가 필요합니다.</li>
        </ul>
        <div><a href="https://github.com/jedaeroweb/pamphlet">GitHub에서 무료로 받기</a></div>
      HTML
    },
    {
      title: '2026년 12월 업데이트: 다크 테마, WebP 이미지, 데모 모드',
      content: <<~HTML
        <div>무료 홈페이지 템플릿 Pamphlet의 2026년 12월 업데이트 소식입니다. 다크 테마와 WebP 이미지 변환을 더하고, 로그인과 관리자 화면, 검색 노출 설정을 다듬었습니다.</div>
        <h1>방문자 화면</h1>
        <ul>
        <li><strong>다크 테마</strong>: 처음에는 기기 설정을 따르고, 밝은 테마와 어두운 테마를 직접 고를 수도 있습니다.</li>
        <li><strong>WebP 이미지</strong>: 올린 사진을 WebP 형식으로 자동 변환합니다.</li>
        </ul>
        <h1>관리자 화면</h1>
        <ul>
        <li><strong>보임 스위치</strong>: 목록에서 글을 바로 숨기거나 다시 보이게 할 수 있습니다.</li>
        <li><strong>로그인</strong>: Devise 대신 Rails 8 방식의 기본 인증을 씁니다.</li>
        <li><strong>데모 모드</strong>: 체험용 계정을 미리 채워 두어 버튼 하나로 로그인합니다.</li>
        </ul>
        <h1>검색 노출(SEO)</h1>
        <ul>
        <li>사이트맵에 공개 글과 사진이 자동으로 들어갑니다.</li>
        <li>블로그와 공지사항이 글마다 자기 내용에 맞는 검색 설명을 갖습니다.</li>
        <li>글에 쓴 소제목과 목록이 화면에도 그대로 나옵니다.</li>
        </ul>
        <div>전체 변경 내역은 <a href="https://github.com/jedaeroweb/pamphlet/commits/main">GitHub</a>에서 볼 수 있고, 불편한 점은 <a href="https://github.com/jedaeroweb/pamphlet/issues">Issues</a>에 남겨 주세요.</div>
      HTML
    }
  ].freeze

  module_function

  # 여러 번 실행해도 글이 늘지 않는다. 첫 공지는 1번 글을 덮어쓰고, 나머지는 제목으로 찾는다
  def upsert!
    POSTS.each_with_index.map do |post, index|
      notice = index.zero? ? Notice.find_or_initialize_by(id: 1) : Notice.find_or_initialize_by(title: post[:title])
      notice.user_id ||= 1
      notice.update!(title: post[:title], content: post[:content].delete("\n"), enable: true)
      notice
    end
  end
end

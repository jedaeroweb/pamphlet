# 데모 사이트를 소개하는 블로그 글 3개. db/seeds.rb 와 `bin/rails demo:blogs` 가 함께 쓴다.
# 소제목은 편집기(Trix)가 지원하는 h1 으로 쓴다 (화면에는 h2 로 나온다 — PostsHelper#post_body)
module PromoBlogs
  POSTS = [
    {
      title: '홈페이지, 처음부터 만들지 마세요: 무료 템플릿 Pamphlet',
      description: '소개, 사진첩, 블로그, 상담 문의, 관리자 화면까지 갖춘 무료 홈페이지 템플릿입니다. 지금 보고 계신 이 사이트가 바로 그 결과물입니다.',
      image: 'home.png',
      content: <<~HTML
        <div>분양 안내, 매장 소개, 행사 홍보. 내용은 달라도 필요한 화면은 비슷합니다. 소개 글, 사진, 오시는 길, 공지, 그리고 문의받을 곳입니다.</div>
        <div>Pamphlet은 이 화면들을 미리 만들어 둔 <strong>무료 홈페이지 템플릿</strong>입니다. 지금 보고 계신 사이트가 바로 Pamphlet으로 만든 데모이고, 화면에 나오는 분양 내용은 모두 예시입니다.</div>
        <h1>방문자는 이런 화면을 봅니다</h1>
        <ul>
        <li><strong>소개와 약력</strong>: 무엇을 하는 곳인지, 어떤 길을 걸어왔는지 보여줍니다.</li>
        <li><strong>찾아오는 길</strong>: 지도를 보고 네이버·카카오 지도로 바로 넘어갈 수 있습니다.</li>
        <li><strong>사진첩과 블로그</strong>: 분류별로 나눠 보여줍니다.</li>
        <li><strong>상담 문의</strong>: 회원가입 없이 이름과 연락처만으로 남길 수 있습니다.</li>
        </ul>
        <div>휴대폰에서도 화면에 맞게 보이고, 밝은 테마와 어두운 테마를 모두 지원합니다.</div>
        <h1>운영자는 관리자 화면에서 고칩니다</h1>
        <div>블로그, 사진, 약력, 공지사항은 관리자 화면에서 직접 올리고 고칩니다. 잠시 내리고 싶은 글은 지우지 않고 스위치로 숨기면 됩니다. 들어온 문의도 같은 곳에서 확인합니다.</div>
        <h1>검색과 공유 준비도 되어 있습니다</h1>
        <div>페이지별 제목과 설명, 공유 미리보기, 사이트맵, RSS가 들어 있습니다. 검색 순위를 보장하지는 않지만, 검색엔진이 내용을 읽는 데 필요한 기본은 갖추고 시작합니다.</div>
        <h1>정말 무료인가요?</h1>
        <div>네. MIT 라이선스로 공개한 오픈소스라서 회사 홈페이지나 고객 납품용으로도 무료로 쓰고 고칠 수 있습니다. 서버와 도메인 비용은 별도입니다.</div>
        <div><a href="/admins/login">관리자 화면 직접 써보기</a><br><a href="https://github.com/jedaeroweb/pamphlet">GitHub에서 Pamphlet 받기</a></div>
      HTML
    },
    {
      title: '가입 없이 관리자 화면을 직접 써보세요',
      description: '데모 관리자 화면은 로그인 버튼만 누르면 열립니다. 글을 올리고, 숨기고, 문의를 확인하는 과정을 순서대로 따라 해보세요.',
      image: 'admin.png',
      content: <<~HTML
        <div>홈페이지는 만든 다음이 더 중요합니다. 공지 하나 올리는 일이 번거로우면 금방 손을 놓게 되니까요. 그래서 이 데모는 방문자 화면뿐 아니라 <strong>관리자 화면까지 모두 열어 두었습니다.</strong></div>
        <h1>1. 로그인 버튼만 누르기</h1>
        <div><a href="/admins/login">관리자 로그인</a>으로 가면 체험용 계정이 이미 채워져 있습니다. 가입할 필요 없이 로그인 버튼만 누르세요.</div>
        <h1>2. 글 하나 올려보기</h1>
        <div>게시판 관리에서 블로그를 고르고 신규 버튼을 누릅니다. 제목과 내용을 쓰고 저장한 뒤 <a href="/blogs">블로그</a>로 가면 방금 쓴 글이 맨 위에 보입니다. 굵은 글씨, 소제목, 목록은 편집기 버튼으로 넣습니다.</div>
        <h1>3. 스위치로 숨겨보기</h1>
        <div>목록에서 글 옆의 보임 스위치를 꺼보세요. 글은 그대로 남아 있고 방문자에게만 보이지 않습니다. 기간이 끝난 행사나 아직 준비 중인 사진에 쓰기 좋습니다.</div>
        <h1>4. 문의 남기고 확인하기</h1>
        <div><a href="/contacts/new">문의 화면</a>에서 상담을 남긴 다음, 관리자 화면의 고객등록 및 문의에서 찾아보세요. 고객이 남긴 문의가 운영자에게 어떻게 보이는지 알 수 있습니다.</div>
        <blockquote>누구나 들어올 수 있는 데모입니다. 문의와 글에는 실제 이름, 전화번호, 이메일을 쓰지 말고 가짜 정보를 넣어 주세요.</blockquote>
        <h1>써보니 마음에 드셨다면</h1>
        <div>방금 만져본 화면이 템플릿에 그대로 들어 있습니다. <a href="https://github.com/jedaeroweb/pamphlet">GitHub에서 무료로 받아</a> 내 내용으로 바꿔 보세요.</div>
      HTML
    },
    {
      title: '분양 데모를 우리 회사 홈페이지로 바꾸는 방법',
      description: '분양 사이트가 아니어도 괜찮습니다. 매장, 회사, 행사 홈페이지로 바꿀 때 무엇을 고치고, 공개 전에 무엇을 확인해야 하는지 정리했습니다.',
      image: 'contact.png',
      content: <<~HTML
        <div>데모는 오피스텔 분양 사이트처럼 꾸며져 있지만, 분양에만 쓰는 템플릿은 아닙니다. 문구와 사진을 바꾸면 다른 용도로도 쓸 수 있습니다.</div>
        <h1>이렇게 바꿔 쓸 수 있습니다</h1>
        <ul>
        <li><strong>매장</strong>: 사진첩에는 메뉴와 매장 사진, 문의에는 예약과 단체 주문</li>
        <li><strong>회사</strong>: 약력에는 연혁, 블로그에는 작업 사례, 문의에는 견적 요청</li>
        <li><strong>행사</strong>: 공지사항에는 일정, 찾아오는 길에는 행사장, 문의에는 참가 신청</li>
        </ul>
        <h1>코드 없이 바꾸는 것</h1>
        <div>블로그, 사진첩, 약력, 공지사항은 관리자 화면에서 바꿉니다. 설치가 끝난 뒤 평소 운영은 대부분 여기에서 이루어집니다.</div>
        <h1>파일을 고쳐야 하는 것</h1>
        <div>사이트 이름과 전화번호, 로고와 메뉴, 첫 화면 문구, 주소와 지도, 색상, 분류 이름은 파일이나 초기 데이터에서 바꿉니다. 어느 파일인지는 <a href="https://github.com/jedaeroweb/pamphlet#readme">사용 설명서</a>에 정리되어 있습니다.</div>
        <div>설치와 서버 배포에는 <strong>Ruby on Rails를 다뤄본 사람</strong>이 필요합니다. 직접 하기 어렵다면 주변 개발자에게 이 글과 설명서를 함께 보내 주세요.</div>
        <h1>공개하기 전에 꼭 확인하세요</h1>
        <ul>
        <li>기본 관리자 계정의 이메일과 비밀번호를 바꿉니다. 누구나 아는 값입니다.</li>
        <li>데모 모드를 끕니다. 켜져 있으면 로그인 정보가 화면에 그대로 나옵니다.</li>
        <li>광고 코드를 내 것으로 바꾸거나 지웁니다.</li>
        <li>개인정보처리방침과 도메인을 내 사이트에 맞게 고칩니다.</li>
        <li>문의 폼의 스팸 방지 키를 넣습니다. 없으면 운영 서버에서 문의가 접수되지 않습니다.</li>
        </ul>
        <h1>이제 시작해 보세요</h1>
        <div><a href="https://github.com/jedaeroweb/pamphlet/generate">이 템플릿으로 내 저장소 만들기</a><br><a href="https://github.com/jedaeroweb/pamphlet/issues">궁금한 점이나 버그 남기기</a></div>
      HTML
    }
  ].freeze

  module_function

  # 여러 번 실행해도 글이 늘지 않는다. 첫 글은 1번 글을 덮어쓰고, 나머지는 제목으로 찾는다
  def upsert!
    POSTS.each_with_index.map do |post, index|
      blog = index.zero? ? Blog.find_or_initialize_by(id: 1) : Blog.find_or_initialize_by(title: post[:title])
      blog.user_id ||= 1
      blog.blog_category_id ||= BlogCategory.order(:id).pick(:id)
      blog.assign_attributes(title: post[:title], description: post[:description], content: post[:content].delete("\n"), enable: true)
      if blog.blog_picture.nil?
        File.open(Rails.root.join('docs/images', post[:image])) do |file|
          blog.build_blog_picture(picture: file)
          blog.save!
        end
      else
        blog.save!
      end
      blog
    end
  end
end

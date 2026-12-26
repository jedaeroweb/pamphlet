# 블로그·공지사항 글 화면 공통
module PostsHelper
  # 편집기로 쓴 서식(소제목·목록·굵게·링크)을 그대로 보여준다. HTML 정리는 ActionText 가 한다.
  # 글 제목이 이미 h1 이므로 본문 소제목은 h2 로 낮추고, 태그 없이 저장된 글은 줄바꿈만 살린다
  def post_body(post)
    source = post.content&.body&.to_html.to_s
    return simple_format(source) unless source.match?(/<[a-z]/i)

    post.content.to_s.gsub(%r{(</?)h1\b}i, '\1h2').html_safe
  end
end

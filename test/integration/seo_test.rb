require "test_helper"

# 검색엔진·공유 미리보기용 출력 (제목, canonical, og:image, 구조화 데이터, RSS, 사이트맵)
class SeoTest < ActionDispatch::IntegrationTest
  setup do
    user = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111",
                        password: "password123", admin: true)
    @category = BlogCategory.create!(title: "분양소식")
    @blog = Blog.create!(blog_category: @category, user: user, title: "글 </script> 제목", content: "본문 & 내용")
    BlogPicture.create!(blog: @blog, picture: photo_upload)
    @hidden = Blog.create!(blog_category: @category, user: user, title: "숨긴 글", content: "본문", enable: false)
    @notice = Notice.create!(user: user, title: "공지사항 글", content: "본문")
    @first_album  = GalleryCategory.create!(title: "현장사진")
    @second_album = GalleryCategory.create!(title: "조감도")
    @gallery = Gallery.create!(gallery_category: @first_album, title: "사진 한 장", content: "설명", photo: photo_upload)
    @history = History.create!(user: user, year: 2026, title: "분양 시작", content: "연혁 내용")
  end

  def photo_upload
    Rack::Test::UploadedFile.new(Rails.root.join("test/fixtures/files/avatar.png"), "image/png")
  end

  def canonical
    css_select("link[rel=canonical]").first["href"]
  end

  def json_ld
    css_select("script[type='application/ld+json']").map { |node| JSON.parse(node.text) }
  end

  test "공개 화면마다 제목이 다르고 h1 은 비어 있지 않은 하나뿐이다" do
    paths = [root_path, intro_index_path, locations_path, histories_path, galleries_path, blogs_path, notices_path,
             new_contact_path, privacy_path, blog_path(@blog), notice_path(@notice), gallery_path(@gallery), history_path(@history),
             blogs_path(blog_category_id: @category.id), blogs_path(page: 2)]
    titles = paths.map do |path|
      get path
      assert_response :success, path
      assert_equal 1, css_select("h1").size, path
      assert css_select("h1").text.strip.present?, path
      assert_match %r{\Ahttps?://}, css_select("meta[property='og:image']").first["content"], path
      css_select("title").text
    end
    assert_equal titles.uniq, titles
  end

  test "글 상세의 h1 은 글 제목이다" do
    get notice_path(@notice)
    assert_select "h1", @notice.title
  end

  test "canonical 은 카테고리만 남기고 나머지 파라미터는 버린다" do
    get blogs_path(blog_category_id: @category.id, list_type: "list")
    assert_equal blogs_url(blog_category_id: @category.id), canonical
    get blogs_path(blog_category_id: 0)
    assert_equal blogs_url, canonical
    get galleries_path(gallery_category_id: @first_album.id)
    assert_equal galleries_url, canonical
    get galleries_path(gallery_category_id: @second_album.id)
    assert_equal galleries_url(gallery_category_id: @second_album.id), canonical
  end

  test "번역된 화면의 canonical 에는 언어가 붙는다" do
    get blogs_path(blog_category_id: @category.id, list_type: "list", locale: "en")
    assert_equal blogs_url(blog_category_id: @category.id, locale: "en"), canonical
  end

  test "대표 이미지와 구조화 데이터 이미지는 절대 주소이고, 제목에 script 태그가 있어도 깨지지 않는다" do
    get blog_path(@blog)
    image = css_select("meta[property='og:image']").first["content"]
    assert_equal "http://www.example.com#{@blog.blog_picture.picture.large_thumb.url}", image
    posting = json_ld.find { |data| data["@type"] == "BlogPosting" }
    assert_equal @blog.title, posting["headline"]
    assert_equal image, posting["image"]

    get gallery_path(@gallery)
    assert_match %r{\Ahttp://www.example.com/uploads/}, json_ld.find { |data| data["@type"] == "ImageGallery" }.dig("image", "contentUrl")
  end

  test "asset_host 가 // 로 시작해도 og:image 는 프로토콜을 포함한다" do
    original = ActionController::Base.asset_host
    ActionController::Base.asset_host = "//cdn.example.com/pamphlet"
    get root_path
    assert_match %r{\Ahttp://cdn\.example\.com/pamphlet/}, css_select("meta[property='og:image']").first["content"]
  ensure
    ActionController::Base.asset_host = original
  end

  test "하위 화면에는 경로(BreadcrumbList)가 있고 홈에는 없다" do
    get blog_path(@blog)
    items = json_ld.find { |data| data["@type"] == "BreadcrumbList" }["itemListElement"]
    assert_equal [root_url, blogs_url, blog_url(@blog)], items.map { |item| item["item"] }

    get root_path
    assert_equal ["WebSite"], json_ld.map { |data| data["@type"] }
  end

  test "RSS 는 이 사이트 주소로 연결되고 숨긴 글은 빠진다" do
    get feed_path(format: :rss)
    assert_response :success
    rss = Nokogiri::XML(response.body, &:strict)
    assert_equal I18n.t(:application_name), rss.at_xpath("//channel/title").text
    assert_equal [blog_url(@blog)], rss.xpath("//item/link").map(&:text)
    assert_includes rss.at_xpath("//item/description").text, "본문 &amp; 내용"
  end

  test "사이트맵에 숨긴 글은 빠진다" do
    get sitemap_path
    assert_includes response.body, blog_url(@blog)
    assert_not_includes response.body, "#{blog_url(@hidden)}<"
  end

  test "모달 조각 화면은 noindex 이고 없는 소개 상세 주소는 404 다" do
    get privacy_path(popup: true)
    assert_equal "noindex", response.headers["X-Robots-Tag"]
    assert_select ".modal-body .privacy-content"
    assert_not_includes response.body, "<html"
    get privacy_path
    assert_nil response.headers["X-Robots-Tag"]
    assert_select "#site-header"
    get "/intro/1"
    assert_response :not_found
  end
end

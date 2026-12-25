require "test_helper"

# 다국어: 선택창은 없고 ?locale= 로 언어를 바꾼다. 모든 문구는 t() 로 나와야 한다
class LocaleTest < ActionDispatch::IntegrationTest
  LOCALES = %w[en ja zh-CN].freeze

  setup do
    # 등록된 글(DB)은 번역 대상이 아니므로 한글 없는 내용으로 만든다
    @admin = User.create!(email: "admin@example.com", nickname: "Admin", phone: "010-1111-1111", password: "password123", admin: true)
    @customer = User.create!(email: "guest@example.com", nickname: "Guest", phone: "010-2222-2222", password: "password123")
    @blog_category = BlogCategory.create!(title: "News")
    @blog = Blog.create!(blog_category: @blog_category, user: @admin, title: "Blog post", content: "Body")
    @notice = Notice.create!(user: @admin, title: "Notice post", content: "Body")
    @gallery = Gallery.create!(gallery_category: GalleryCategory.create!(title: "Album"), title: "Photo", content: "Text",
                               photo: Rack::Test::UploadedFile.new(Rails.root.join("test/fixtures/files/avatar.png"), "image/png"))
    @history = History.create!(user: @admin, year: 2026, month: 3, title: "Start", content: "Text")
    @contact_category = ContactCategory.create!(title: "Visit")
    @contact = Contact.create!(user: @customer, contact_category: @contact_category, content: "Hello")
  end

  def flatten(hash, prefix = nil)
    hash.flat_map do |key, value|
      path = [prefix, key].compact.join(".")
      value.is_a?(Hash) && !(value.keys.map(&:to_s) - %w[one other]).empty? ? flatten(value, path) : [path]
    end
  end

  def app_keys(locale)
    Dir[Rails.root.join("config/locales/*.yml")].flat_map do |file|
      flatten(YAML.load_file(file, aliases: true, permitted_classes: [Symbol])[locale] || {})
    end.uniq.sort
  end

  def assert_translated(path)
    get path
    assert_response :success, path
    assert_no_match(/translation[ _]missing/i, response.body, path)
    # 지도 검색 주소(%EA..)는 인코딩되어 있어 걸리지 않는다
    assert_empty response.body.scan(/[^\n]*[가-힣][^\n]*/), "#{path} 에 번역되지 않은 문구가 있습니다"
  end

  test "네 언어의 번역 키가 모두 같다" do
    LOCALES.each { |locale| assert_equal app_keys("ko"), app_keys(locale), locale }
  end

  test "공개 화면에 한국어가 남지 않는다" do
    LOCALES.each do |locale|
      [root_path, intro_index_path, locations_path, histories_path, history_path(@history), galleries_path, gallery_path(@gallery),
       blogs_path, blogs_path(list_type: "list"), blogs_path(list_type: "module"), blog_path(@blog), notices_path, notices_path(list_type: "list"), notice_path(@notice),
       new_contact_path, contact_path(@contact), privacy_path, privacy_path(popup: true), new_user_session_path,
       new_user_registration_path, new_user_password_path, new_admin_session_path, feed_path(format: :rss)].each do |path|
        assert_translated "#{path}#{path.include?('?') ? '&' : '?'}locale=#{locale}"
      end
    end
  end

  test "로그인한 화면과 관리자 화면에 한국어가 남지 않는다" do
    post user_session_path, params: { user: { email: @admin.email, password: "password123" } }
    get root_path # 로그인 알림은 로그인할 때의 언어(한국어)로 한 번 나온다
    LOCALES.each do |locale|
      [root_path, edit_user_registration_path, edit_admin_registration_path, new_history_path, edit_history_path(@history), histories_path,
       new_blog_path, edit_blog_path(@blog), new_notice_path, new_gallery_path, edit_gallery_path(@gallery),
       admin_root_path, admin_contacts_path, admin_contact_path(@contact), admin_users_path, admin_user_path(@customer), new_admin_user_path, edit_admin_user_path(@customer),
       admin_blogs_path, admin_blog_path(@blog), new_admin_blog_path, admin_notices_path, admin_notice_path(@notice), new_admin_notice_path,
       admin_histories_path, admin_history_path(@history), new_admin_history_path, admin_galleries_path, admin_gallery_path(@gallery), new_admin_gallery_path].each do |path|
        assert_translated "#{path}?locale=#{locale}"
      end
    end
  end

  test "입력 오류도 번역된다" do
    LOCALES.each do |locale|
      post contacts_path(locale: locale), params: { contact: { name: "", phone: "", email: "bad", raw_content: "" } }
      assert_response :unprocessable_content
      assert_no_match(/[가-힣]|translation[ _]missing/i, response.body)
      assert_select ".field-error", text: I18n.t("activerecord.errors.models.contact.attributes.name.blank", locale: locale)

      post user_registration_path(locale: locale), params: { user: { email: "", nickname: "", phone: "", password: "a", password_confirmation: "b" } }
      assert_no_match(/[가-힣]|translation[ _]missing/i, response.body)
    end
  end

  test "고른 언어는 다음 화면과 로그인 뒤에도 이어지고, 다른 요청에는 남지 않는다" do
    get root_path(locale: "en")
    assert_select "html[lang=en]"
    get edit_user_registration_path # 로그인 후 언어가 없는 이 주소로 돌아온다
    post user_session_path, params: { user: { email: @admin.email, password: "password123" } }
    get root_path
    assert_select "html[lang=en]"
    assert_equal :ko, I18n.locale

    get root_path(locale: "ko")
    assert_select "html[lang=ko]"
    get root_path(locale: "xx")
    assert_select "html[lang=ko]"
  end

  test "언어를 골라도 홈은 홈으로 표시되고 언어 선택창은 없다" do
    [root_path(locale: "en"), root_path].each do |path|
      get path
      assert_select "h1.logo"
      assert_select ".page-header", false
      assert_select "#language-selector", false
    end
    assert_select "a[href=?]", blogs_path(locale: "en")
  end

  test "비밀번호 재설정 메일도 고른 언어로 간다" do
    I18n.with_locale(:en) do
      mail = PasswordsMailer.reset(@admin)
      assert_equal I18n.t("authentication.mail_subject"), mail.subject
      assert_includes mail.text_part.decoded, "locale=en"
      assert_no_match(/[가-힣]/, mail.text_part.decoded + mail.html_part.decoded)
    end
  end
end

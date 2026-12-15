require "test_helper"

# 게시판 관리 목록의 보임/숨김 스위치와, 숨긴 글이 공개 화면에 나오지 않는지
class AdminEnableToggleTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
    @member = User.create!(email: "member@example.com", nickname: "회원", phone: "010-2222-2222", password: "password123")
    photo = Rack::Test::UploadedFile.new(Rails.root.join("test/fixtures/files/avatar.png"), "image/png")
    @records = [
      Notice.create!(user: @admin, title: "스위치 공지", content: "본문"),
      Blog.create!(blog_category: BlogCategory.create!(title: "소식"), user: @admin, title: "스위치 블로그", content: "본문"),
      Gallery.create!(gallery_category: GalleryCategory.create!(title: "현장"), title: "스위치 사진", content: "설명", photo: photo),
      History.create!(user: @admin, year: 2026, title: "스위치 약력", content: "본문")
    ]
  end

  def toggle(record, enable)
    patch polymorphic_path([:toggle_enable, :admin, record]), params: { enable: enable }, as: :json
  end

  test "목록의 스위치로 숨기고 다시 보이게 할 수 있다" do
    sign_in @admin, scope: :user
    @records.each do |record|
      get polymorphic_path([:admin, record.class])
      assert_select "[data-enable-toggle-url-value=?] input[role=switch][checked]", polymorphic_path([:toggle_enable, :admin, record])

      toggle record, false
      assert_response :success
      assert_equal false, response.parsed_body["enable"]
      assert_not record.reload.enable

      get polymorphic_path([:admin, record.class])
      assert_select "input[role=switch]:not([checked])", 1

      toggle record, true
      assert record.reload.enable
    end
  end

  test "관리자가 아니면 바꿀 수 없다" do
    [nil, @member].each do |user|
      sign_in user, scope: :user if user
      @records.each do |record|
        toggle record, false
        assert_response :redirect
        assert record.reload.enable
      end
    end
  end

  test "숨긴 글은 공개 목록, 홈, 상세에 나오지 않고 관리자는 상세를 볼 수 있다" do
    @records.each do |record|
      get polymorphic_path(record.class)
      assert_includes response.body, record.title
      get polymorphic_path(record)
      assert_response :success

      record.update!(enable: false)
      get polymorphic_path(record.class)
      assert_response :success
      assert_not_includes response.body, record.title
      get polymorphic_path(record)
      assert_response :not_found
    end
    get root_path
    @records.each { |record| assert_not_includes response.body, record.title }

    sign_in @admin, scope: :user
    @records.each do |record|
      get polymorphic_path(record)
      assert_response :success
    end
  end
end

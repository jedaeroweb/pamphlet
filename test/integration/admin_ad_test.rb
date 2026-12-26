require "test_helper"

# 관리자 화면의 광고는 데모(DEMO=true)의 목록 화면에만 나온다
class AdminAdTest < ActionDispatch::IntegrationTest
  setup do
    @env = ENV["DEMO"]
    @admin = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
    @notice = Notice.create!(user: @admin, title: "공지 제목", content: "본문")
    @lists = [admin_root_path, admin_contacts_path, admin_users_path, admin_notices_path, admin_blogs_path, admin_galleries_path, admin_histories_path]
    sign_in_as @admin
  end

  teardown { ENV["DEMO"] = @env }

  test "데모이면 목록 화면마다 광고가 하나 나온다" do
    ENV["DEMO"] = "true"
    @lists.each do |path|
      get path
      assert_response :success, path
      assert_select "#main #sl_ad", 1, path
    end
  end

  test "데모라도 상세·작성·수정 화면에는 나오지 않는다" do
    ENV["DEMO"] = "true"
    [admin_notice_path(@notice), new_admin_notice_path, edit_admin_notice_path(@notice)].each do |path|
      get path
      assert_response :success, path
      assert_select "#sl_ad", 0, path
    end
  end

  test "데모가 아니면 나오지 않는다" do
    [nil, "false"].each do |value|
      ENV["DEMO"] = value
      @lists.each do |path|
        get path
        assert_select "#sl_ad", 0, path
      end
    end
  end
end

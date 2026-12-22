require "test_helper"

class DemoLoginTest < ActionDispatch::IntegrationTest
  KEYS = %w[DEMO DEMO_USER_LOGIN DEMO_USER_PASSWORD DEMO_ADMIN_LOGIN DEMO_ADMIN_PASSWORD].freeze

  setup do
    @env = ENV.to_h.slice(*KEYS)
    KEYS.each { |key| ENV.delete(key) }
    @admin = User.create!(email: "admin@jedaeroweb.co.kr", nickname: "관리자", phone: "010-1111-1111", password: "a12345", admin: true)
    @member = User.create!(email: "user@jedaeroweb.co.kr", nickname: "회원", phone: "010-2222-2222", password: "a12345")
  end

  teardown { KEYS.each { |key| ENV[key] = @env[key] } }

  test "DEMO 가 없거나 false 이면 로그인 폼이 비어 있다" do
    [nil, "", "false"].each do |value|
      ENV["DEMO"] = value
      assert_equal [nil, nil], form_values(new_user_session_path)
      assert_equal [nil, nil], form_values(new_admin_session_path)
    end
  end

  test "데모 계정을 환경변수로 바꿀 수 있다" do
    ENV.update("DEMO" => "true", "DEMO_USER_LOGIN" => "a@example.com", "DEMO_USER_PASSWORD" => "pw-a",
               "DEMO_ADMIN_LOGIN" => "b@example.com", "DEMO_ADMIN_PASSWORD" => "pw-b")
    assert_equal ["a@example.com", "pw-a"], form_values(new_user_session_path)
    assert_equal ["b@example.com", "pw-b"], form_values(new_admin_session_path)
  end

  test "채워진 회원 폼을 그대로 보내면 로그인된다" do
    ENV["DEMO"] = "true"
    email, password = form_values(new_user_session_path)
    post user_session_path, params: { user: { email: email, password: password } }
    assert_redirected_to root_path
    get edit_user_registration_path
    assert_response :success
  end

  test "채워진 관리자 폼을 그대로 보내면 관리자 화면으로 간다" do
    ENV["DEMO"] = "true"
    email, password = form_values(new_admin_session_path)
    post user_session_path, params: { admin_login: true, user: { email: email, password: password } }
    assert_redirected_to admin_root_path
    follow_redirect!
    assert_response :success
  end

  test "데모 계정은 수정하거나 탈퇴할 수 없다" do
    ENV["DEMO"] = "true"
    changes = { user: { nickname: "변경", current_password: "a12345" } }

    sign_in_as @member
    patch user_registration_path, params: changes
    assert_redirected_to edit_user_registration_path
    assert_no_difference("User.count") { delete user_registration_path }
    assert_equal "회원", @member.reload.nickname

    sign_in_as @admin
    patch admin_registration_path, params: changes
    assert_redirected_to edit_admin_registration_path
    assert_equal "관리자", @admin.reload.nickname
  end

  test "데모 모드가 아니면 같은 계정도 수정할 수 있다" do
    sign_in_as @member
    patch user_registration_path, params: { user: { nickname: "변경", current_password: "a12345" } }
    assert_equal "변경", @member.reload.nickname
  end

  private

  def form_values(path)
    get path
    assert_response :success
    %w[email password].map { |field| css_select("input[name='user[#{field}]']").first["value"] }
  end
end

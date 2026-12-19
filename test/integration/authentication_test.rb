require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  setup do
    @user = User.create!(email: "member@example.com", nickname: "회원", phone: "010-2222-2222", password: "password123")
    @admin = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
  end

  def login(password: "password123", **attrs)
    post user_session_path, params: { user: { email: @user.email, password: password }.merge(attrs) }
  end

  def reset_link(path, email)
    perform_enqueued_jobs { post path, params: { user: { email: email } } }
    ActionMailer::Base.deliveries.last.text_part.body.to_s[%r{https?://[^/]+(/\S+)}, 1]
  end

  test "Devise 로 만든 기존 비밀번호로 로그인할 수 있다" do
    @user.update_columns(password_digest: "$2a$10$" + BCrypt::Password.create("old-pass", cost: 10).to_s[7..])
    login password: "old-pass"
    assert_redirected_to root_path
    get edit_user_registration_path
    assert_response :success
  end

  test "로그인 기억하기를 켠 경우에만 쿠키가 2주 동안 남는다" do
    login remember_me: "1"
    assert_match(/session_id=.*expires=/i, response.headers["set-cookie"].to_s)
    delete destroy_user_session_path
    login remember_me: "0"
    cookie = Array(response.headers["set-cookie"]).find { |c| c.start_with?("session_id=") }
    assert_no_match(/expires=/i, cookie)
    assert_match(/httponly/i, cookie)
  end

  test "로그아웃하면 예전 쿠키로도 들어갈 수 없다" do
    login
    old = cookies["session_id"]
    delete destroy_user_session_path
    cookies["session_id"] = old
    get edit_user_registration_path
    assert_redirected_to new_user_session_path
  end

  test "비밀번호를 바꾸면 다른 기기만 로그아웃된다" do
    other = open_session
    other.post user_session_path, params: { user: { email: @user.email, password: "password123" } }
    login
    patch user_registration_path, params: { user: { password: "newpass1", password_confirmation: "newpass1", current_password: "password123" } }
    get edit_user_registration_path
    assert_response :success
    other.get edit_user_registration_path
    other.assert_redirected_to new_user_session_path
  end

  test "메일의 링크로 비밀번호를 다시 정하고, 링크는 한 번만 쓸 수 있다" do
    link = reset_link(user_password_path, @user.email)
    assert link.start_with?("/users/password/edit")
    token = Rack::Utils.parse_query(URI(link).query)["reset_password_token"]
    get link
    assert_response :success

    patch user_password_path, params: { reset_password_token: token, user: { password: "", password_confirmation: "" } }
    assert_select "#error_explanation"
    patch user_password_path, params: { reset_password_token: token, user: { password: "newpass1", password_confirmation: "다름" } }
    assert_select "#error_explanation"
    patch user_password_path, params: { reset_password_token: token, user: { password: "newpass1", password_confirmation: "newpass1" } }
    assert_redirected_to root_path
    get edit_user_registration_path
    assert_response :success

    delete destroy_user_session_path
    get link
    assert_redirected_to new_user_session_path
    login password: "newpass1"
    assert_redirected_to root_path
  end

  test "관리자는 관리자 화면 링크로 비밀번호를 다시 정한다" do
    get new_admin_password_path
    assert_response :success
    link = reset_link(admin_password_path, @admin.email)
    assert link.start_with?("/admins/password/edit")
    token = Rack::Utils.parse_query(URI(link).query)["reset_password_token"]
    get link
    assert_select "form[action=?]", admin_password_path
    patch admin_password_path, params: { reset_password_token: token, user: { password: "newpass1", password_confirmation: "newpass1" } }
    assert_redirected_to admin_root_path
  end

  test "비밀번호 재설정은 가입된 이메일인지 알려주지 않는다" do
    assert_no_enqueued_emails { post user_password_path, params: { user: { email: "nobody@example.com" } } }
    unknown = [response.location, flash[:notice]]
    post user_password_path, params: { user: { email: @user.email } }
    assert_equal unknown, [response.location, flash[:notice]]
  end

  test "로그인이 필요한 화면에서 넘어와 가입하면 그 화면으로 돌아간다" do
    get edit_user_registration_path
    post user_registration_path, params: { user: { email: "new@example.com", nickname: "새회원", phone: "010", password: "password123", password_confirmation: "password123" } }
    assert_redirected_to edit_user_registration_path
  end

  test "탈퇴하면 계정과 로그인 기록이 지워진다" do
    login
    delete user_registration_path
    assert_redirected_to root_path
    assert_not User.exists?(@user.id)
    assert_equal 0, Session.where(user_id: @user.id).count
  end
end

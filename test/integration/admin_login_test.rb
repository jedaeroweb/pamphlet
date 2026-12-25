require "test_helper"

# 관리자 = users.admin 이 true 인 회원. 로그인은 user 로 하고 /admin 은 admin 여부로만 막는다.
class AdminLoginTest < ActionDispatch::IntegrationTest
  setup do
    @admin  = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111",
                           password: "password123", admin: true)
    @member = User.create!(email: "member@example.com", nickname: "회원", phone: "010-2222-2222",
                           password: "password123")
  end

  def admin_login(user, password: "password123")
    post user_session_path, params: { admin_login: true, user: { email: user.email, password: password } }
  end

  test "관리자 로그인 화면이 열린다" do
    get new_admin_session_path
    assert_response :success
    assert_select "form[action='#{user_session_path}'] input[name=admin_login]"
  end

  test "로그인하지 않으면 /admin 은 관리자 로그인 화면으로 보낸다" do
    get admin_root_path
    assert_redirected_to new_admin_session_path
  end

  test "admin=true 회원은 관리자 로그인 화면에서 로그인하면 /admin 으로 간다" do
    admin_login @admin
    assert_redirected_to admin_root_path
    follow_redirect!
    assert_response :success
  end

  test "admin=true 회원은 일반 로그인으로 들어와도 /admin 을 쓸 수 있다" do
    post user_session_path, params: { user: { email: @admin.email, password: "password123" } }
    assert_redirected_to root_path
    get admin_root_path
    assert_response :success
    get admin_blogs_path
    assert_response :success
  end

  test "이미 관리자로 로그인했으면 관리자 로그인 화면 대신 /admin 으로 간다" do
    admin_login @admin
    get new_admin_session_path
    assert_redirected_to admin_root_path
  end

  test "admin=false 회원은 /admin 에 들어갈 수 없다" do
    admin_login @member
    assert_redirected_to root_path
    get admin_root_path
    assert_redirected_to new_admin_session_path
  end

  test "비밀번호가 틀리면 관리자 로그인 화면으로 돌아간다" do
    admin_login @admin, password: "wrong-password"
    assert_redirected_to new_admin_session_path
    get admin_root_path
    assert_redirected_to new_admin_session_path
  end

  test "관리자 화면에서 로그아웃하면 로그인이 풀린다" do
    admin_login @admin
    delete destroy_admin_session_path
    assert_redirected_to new_admin_session_path
    get admin_root_path
    assert_redirected_to new_admin_session_path
  end

  test "관리자는 헤더 링크로 사용자 화면과 관리자 화면을 오간다" do
    admin_login @admin
    get root_path
    assert_select "#top-menu a[href='#{admin_root_path}'] .material-icons"
    assert_select "#main-nav a[href='#{admin_root_path}'] .material-icons"
    get admin_blogs_path
    assert_select "#top-menu a[href='#{root_path}'] .material-icons"
  end

  test "일반 회원과 비회원에게는 관리자 화면 링크가 없다" do
    get root_path
    assert_select "#site-header a[href='#{admin_root_path}']", false
    admin_login @member
    get root_path
    assert_select "#site-header a[href='#{admin_root_path}']", false
  end
end

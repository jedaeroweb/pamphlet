require "test_helper"

class AdminProfileTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
    @member = User.create!(email: "member@example.com", nickname: "회원", phone: "010-2222-2222", password: "password123")
  end

  test "헤더의 관리자 이름을 누르면 정보 수정 화면이 열린다" do
    sign_in @admin, scope: :user
    get admin_root_path
    assert_select "#admin-info a[href=?]", edit_admin_registration_path, text: "관리자"
    get edit_admin_registration_path
    assert_response :success
    assert_select "#main-menu"
    assert_select "form.user-edit-form[action=?]", admin_registration_path
    assert_select "input[name='user[nickname]'][value=?]", "관리자"
  end

  test "정보를 수정할 수 있고 admin 값은 바꿀 수 없다" do
    sign_in @admin, scope: :user
    patch admin_registration_path, params: { user: { nickname: "새이름", phone: "010-9999-9999", admin: false, current_password: "password123" } }
    assert_redirected_to edit_admin_registration_path
    @admin.reload
    assert_equal ["새이름", "010-9999-9999", true], [@admin.nickname, @admin.phone, @admin.admin]
  end

  test "비밀번호를 바꿔도 로그인이 유지된다" do
    sign_in @admin, scope: :user
    patch admin_registration_path, params: { user: { password: "newpass456", password_confirmation: "newpass456", current_password: "password123" } }
    follow_redirect!
    assert_response :success
    assert @admin.reload.valid_password?("newpass456")
  end

  test "현재 비밀번호가 틀리면 저장하지 않고 오류를 보여준다" do
    sign_in @admin, scope: :user
    patch admin_registration_path, params: { user: { nickname: "새이름", current_password: "wrong" } }
    assert_response :unprocessable_content
    assert_select "#error_explanation"
    assert_select "#admin-info a", "관리자"
    assert_equal "관리자", @admin.reload.nickname
  end

  test "프로필 사진을 올리면 헤더에도 나온다" do
    sign_in @admin, scope: :user
    patch admin_registration_path, params: { user: { current_password: "password123",
      user_picture_attributes: { picture: fixture_file_upload("avatar.png", "image/png") } } }
    follow_redirect!
    assert_select "#admin-info img"
    assert_select ".user-avatar img"
  end

  test "관리자가 아니면 들어갈 수 없다" do
    get edit_admin_registration_path
    assert_redirected_to new_admin_session_path
    sign_in @member, scope: :user
    get edit_admin_registration_path
    assert_redirected_to new_admin_session_path
    patch admin_registration_path, params: { user: { nickname: "해킹", current_password: "password123" } }
    assert_equal "회원", @member.reload.nickname
  end
end

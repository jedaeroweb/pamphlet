require "test_helper"

class UsersEditTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(email: "member@example.com", nickname: "홍길동", phone: "010-1234-5678",
                         password: "password123", password_confirmation: "password123")
  end

  test "비로그인 사용자는 로그인 화면으로 이동한다" do
    get edit_user_registration_path
    assert_redirected_to new_user_session_path
  end

  test "로그인 사용자는 회원정보 수정 화면을 볼 수 있다" do
    sign_in @user, scope: :user
    get edit_user_registration_path
    assert_response :success
    assert_select "form.user-edit-form"
    assert_select "input[name='user[email]'][value=?]", @user.email
    assert_select "input[name='user[nickname]'][value=?]", @user.nickname
    assert_select "input[name='user[phone]'][value=?]", @user.phone
    assert_select "input[name='user[current_password]']"
  end

  test "현재 비밀번호로 회원정보를 수정할 수 있다" do
    sign_in @user, scope: :user
    patch user_registration_path, params: { user: { nickname: "김철수", phone: "010-0000-0000",
                                                    description: "소개", current_password: "password123" } }
    @user.reload
    assert_equal "김철수", @user.nickname
    assert_equal "010-0000-0000", @user.phone
    assert_equal "소개", @user.description
  end

  test "현재 비밀번호가 틀리면 수정되지 않고 오류를 보여준다" do
    sign_in @user, scope: :user
    patch user_registration_path, params: { user: { nickname: "김철수", current_password: "wrong" } }
    assert_response :success
    assert_select "#error_explanation"
    assert_equal "홍길동", @user.reload.nickname
  end

  test "프로필 사진을 올리고 삭제할 수 있다" do
    sign_in @user, scope: :user
    patch user_registration_path, params: { user: { current_password: "password123",
      user_picture_attributes: { picture: fixture_file_upload("avatar.png", "image/png") } } }
    assert @user.reload.user_picture.present?

    get edit_user_registration_path
    assert_select ".user-avatar img"

    patch user_registration_path, params: { user: { current_password: "password123",
      user_picture_attributes: { id: @user.user_picture.id, _destroy: "1" } } }
    assert_nil @user.reload.user_picture
  end
end

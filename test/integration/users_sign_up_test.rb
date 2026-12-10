require "test_helper"

class UsersSignUpTest < ActionDispatch::IntegrationTest
  def user_params(overrides = {})
    { email: "new@example.com", nickname: "홍길동", phone: "010-1234-5678",
      password: "password123", password_confirmation: "password123" }.merge(overrides)
  end

  test "회원가입 화면을 볼 수 있다" do
    get new_user_registration_path
    assert_response :success
    %w[nickname phone email password password_confirmation].each do |field|
      assert_select "input[name='user[#{field}]'][required]"
    end
  end

  test "회원가입하면 사용자가 생성되고 로그인된다" do
    assert_difference("User.count", 1) do
      post user_registration_path, params: { user: user_params }
    end
    assert_response :redirect
    user = User.find_by!(email: "new@example.com")
    assert_equal "홍길동", user.nickname
    assert_equal "010-1234-5678", user.phone
    assert_nil user.user_picture

    get edit_user_registration_path
    assert_response :success
  end

  test "프로필 사진과 함께 가입할 수 있다" do
    post user_registration_path, params: { user: user_params(
      user_picture_attributes: { picture: fixture_file_upload("avatar.png", "image/png") }) }
    assert User.find_by!(email: "new@example.com").user_picture.picture.present?
  end

  test "필수값이 없으면 가입되지 않고 오류와 입력값을 보여준다" do
    assert_no_difference("User.count") do
      post user_registration_path, params: { user: user_params(phone: "") }
    end
    assert_select "#error_explanation"
    assert_select "input[name='user[nickname]'][value=?]", "홍길동"
  end

  test "가입하면서 관리자 권한을 얻을 수 없다" do
    post user_registration_path, params: { user: user_params(admin: "1") }
    assert_not User.find_by!(email: "new@example.com").admin?
  end

  test "운영 환경에서 로봇 확인에 실패하면 가입되지 않는다" do
    in_production(Users::RegistrationsController, turnstile: false) do
      assert_no_difference("User.count") do
        post user_registration_path, params: { user: user_params }
      end
      assert_select "#error_explanation", /로봇 차단됨/
      assert_select "#turnstile-container"
    end
  end

  test "운영 환경에서 로봇 확인을 통과하면 가입된다" do
    in_production(Users::RegistrationsController, turnstile: true) do
      assert_difference("User.count", 1) do
        post user_registration_path, params: { user: user_params }
      end
    end
  end
end

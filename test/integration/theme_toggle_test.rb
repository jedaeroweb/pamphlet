require "test_helper"

# 테마 전환 버튼은 사용자 화면과 관리자 화면이 같은 것을 쓴다
class ThemeToggleTest < ActionDispatch::IntegrationTest
  test "사용자 화면과 관리자 화면에 같은 전환 버튼이 하나씩 있다" do
    admin = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
    get root_path
    public_button = css_select("footer [data-theme-toggle]").to_s
    assert public_button.present?

    sign_in_as admin
    get admin_notices_path
    assert_response :success
    assert_select "footer [data-theme-toggle]", 1
    assert_equal public_button, css_select("footer [data-theme-toggle]").to_s
    assert_select "[data-bs-theme-value]", 0
  end

  test "관리자 화면도 CSS 보다 먼저 저장된 테마를 적용한다" do
    get new_admin_session_path
    assert_response :success
    assert_operator response.body.index("localStorage.getItem('theme')"), :<, response.body.index("stylesheet")
  end
end

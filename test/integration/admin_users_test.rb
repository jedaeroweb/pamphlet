require "test_helper"

class AdminUsersTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
    @user = User.create!(email: "hong@example.com", nickname: "홍길동", phone: "010-1234-5678", password: "password123")
    @category = ContactCategory.create!(title: "투자")
    @contact = Contact.create!(user: @user, contact_category: @category, content: "분양가 문의")
    sign_in @admin, scope: :user
  end

  test "목록, 상세, 추가, 수정 화면이 열리고 빠진 번역이 없다" do
    get admin_users_path
    assert_select ".board-list .board-col-title a", "홍길동"
    assert_select ".board-list .board-col-count", "1"
    assert_select "a[href=?]", new_admin_user_path

    get admin_user_path(@user)
    assert_select ".board-detail h2", "홍길동"
    assert_select ".customer-contacts a[href=?]", admin_contact_path(@contact), text: /분양가 문의/

    [admin_users_path, admin_user_path(@user), new_admin_user_path, edit_admin_user_path(@user)].each do |path|
      get path
      assert_response :success
      assert_select ".translation_missing", 0
    end
  end

  test "이메일 없이도 고객을 추가하고 그대로 수정할 수 있다" do
    assert_difference "User.count", 1 do
      post admin_users_path, params: { user: { nickname: "김고객", phone: "010-5555-5555", email: "", admin: true } }
    end
    user = User.last
    assert_redirected_to admin_user_path(user)
    assert user.dummy_email?
    assert_not user.admin

    get edit_admin_user_path(user)
    assert_select "input[name='user[email]']:not([value])"
    patch admin_user_path(user), params: { user: { nickname: "김수정", phone: "010-5555-5555", email: "" } }
    assert_redirected_to admin_user_path(user)
    assert_equal "김수정", user.reload.nickname
    patch admin_user_path(user), params: { user: { email: "kim@example.com" } }
    assert_equal "kim@example.com", user.reload.email
  end

  test "필수 항목이 비면 오류를 보여준다" do
    post admin_users_path, params: { user: { nickname: "", phone: "", email: "" } }
    assert_response :unprocessable_content
    assert_select "#error_explanation"
    assert_select "input[name='user[email]']:not([value])"
    patch admin_user_path(@user), params: { user: { nickname: "" } }
    assert_response :unprocessable_content
    assert_select "#error_explanation"
  end

  test "고객을 삭제하면 그 고객의 문의도 지워져 문의 목록이 깨지지 않는다" do
    delete admin_user_path(@user)
    assert_redirected_to admin_users_path
    assert_not Contact.exists?(@contact.id)
    assert ContactCategory.exists?(@category.id)
    get admin_contacts_path
    assert_response :success
  end

  test "관리자 계정은 고객 화면에서 열거나 지울 수 없다" do
    get admin_user_path(@admin)
    assert_response :not_found
    sign_in @admin, scope: :user
    delete admin_user_path(@admin)
    assert_response :not_found
    assert User.exists?(@admin.id)
  end
end

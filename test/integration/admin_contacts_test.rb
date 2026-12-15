require "test_helper"

class AdminContactsTest < ActionDispatch::IntegrationTest
  setup do
    User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
    @category = ContactCategory.create!(title: "투자")
    @contact = create_contact("hong@example.com", "첫째 줄\n둘째 줄")
    post user_session_path, params: { admin_login: true, user: { email: "admin@example.com", password: "password123" } }
  end

  def create_contact(email, content)
    user = User.create!(email: email, nickname: "홍길동", phone: "010-1234-5678", password: "password123")
    Contact.create!(user: user, contact_category: @category, content: content)
  end

  test "문의 상세에 고객 정보와 내용이 나온다" do
    get admin_contact_path(@contact)
    assert_response :success
    assert_select ".contact-detail-category", "투자"
    assert_select ".contact-detail-head h2", "홍길동"
    assert_select "a[href='tel:01012345678']", "010-1234-5678"
    assert_select "a[href='mailto:hong@example.com']"
    assert_includes css_select(".contact-detail-content").text, "첫째 줄\n둘째 줄"
    assert_select ".contact-detail-actions form button", "삭제"
  end

  test "이메일과 내용이 없는 문의도 열리고 더미 이메일은 숨긴다" do
    get admin_contact_path(create_contact("dummy-1700000000-1234@jedaeroweb.co.kr", ""))
    assert_response :success
    assert_select "a[href^='mailto:dummy']", count: 0
    assert_select ".contact-detail-content.contact-detail-empty"
  end

  test "문의를 삭제해도 분류와 같은 분류의 다른 문의는 남는다" do
    other = create_contact("kim@example.com", "다른 문의")
    assert_difference "Contact.count", -1 do
      delete admin_contact_path(@contact)
    end
    assert_redirected_to admin_contacts_path
    assert Contact.exists?(other.id)
    assert ContactCategory.exists?(@category.id)
  end

  test "목록에서 분류를 골라 볼 수 있다" do
    living = ContactCategory.create!(title: "거주")
    other = create_contact("kim@example.com", "거주 문의")
    other.update!(contact_category: living)

    get admin_contacts_path
    assert_response :success
    assert_select ".sub-nav a[href=?]", admin_contacts_path(category: living), "거주"
    assert_select ".board-list tbody tr", 2

    get admin_contacts_path(category: living)
    assert_select ".sub-nav a.active", "거주"
    assert_select ".summary .mark", "1개"
    assert_select ".board-list tbody tr", 1
    assert_select ".board-list tbody .contact-detail-category", "거주"
  end

  test "목록에 수정, 추가 버튼이 없다" do
    get admin_contacts_path
    assert_select "a[href='#{new_admin_contact_path}']", count: 0
    assert_select "a[href='#{edit_admin_contact_path(@contact)}']", count: 0
  end

  test "목록에 연락처와 이메일이 나오고 더미 이메일은 숨긴다" do
    create_contact("dummy-1700000000-1234@jedaeroweb.co.kr", "문의")
    get admin_contacts_path
    assert_select ".board-list a[href='tel:01012345678']", 2
    assert_select ".board-list a[href='mailto:hong@example.com']", 1
    assert_select ".board-list a[href^='mailto:dummy']", 0
    assert_select ".board-list .contact-detail-empty", "입력 안 함"
  end
end

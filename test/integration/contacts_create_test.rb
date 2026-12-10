require "test_helper"

class ContactsCreateTest < ActionDispatch::IntegrationTest
  setup do
    @category = ContactCategory.create!(title: "분양 문의", enable: true)
    @disabled_category = ContactCategory.create!(title: "숨김 분류", enable: false)
  end

  def valid_params(overrides = {})
    {
      contact: {
        contact_category_id: @category.id,
        name: "홍길동",
        phone: "010-1234-5678",
        email: "hong@example.com",
        raw_content: "분양가 문의드립니다."
      }.merge(overrides)
    }
  end

  # ---- 입력 폼 ----

  test "비로그인 사용자는 문의 입력 폼을 볼 수 있다" do
    get new_contact_path
    assert_response :success

    assert_select "form.contact-form"
    assert_select "input[type=radio][name='contact[contact_category_id]'][value='#{@category.id}']"
    assert_select "input[type=radio][value='#{@disabled_category.id}']", count: 0
    assert_select "input[name='contact[name]']"
    assert_select "input[type=tel][name='contact[phone]']"
    assert_select "input[type=email][name='contact[email]']"
    assert_select "textarea[name='contact[raw_content]']"
    assert_select "input#check_s[type=checkbox][required]"
    assert_select "input#submit-btn[type=submit]:not([disabled])"
  end

  test "contact_category_id 파라미터로 분류가 미리 선택된다" do
    other = ContactCategory.create!(title: "기타 문의", enable: true)
    get new_contact_path(contact_category_id: other.id)
    assert_response :success
    assert_select "input[type=radio][value='#{other.id}'][checked]"
    assert_select "input[type=radio][value='#{@category.id}'][checked]", count: 0
  end

  test "분류 파라미터가 없으면 첫 번째 분류가 선택된다" do
    get new_contact_path
    assert_select "input[type=radio][value='#{@category.id}'][checked]"
  end

  # ---- 등록 (비로그인) ----

  test "비로그인 사용자가 문의를 등록하면 사용자와 문의가 생성된다" do
    assert_difference [ "Contact.count", "User.count" ], 1 do
      post contacts_path, params: valid_params
    end

    contact = Contact.last
    assert_redirected_to contact_path(contact)
    assert_equal "문의가 등록되었습니다.", flash[:notice]

    assert_equal @category, contact.contact_category
    assert_equal "분양가 문의드립니다.", contact.content.to_plain_text.strip

    user = contact.user
    assert_equal "홍길동", user.nickname
    assert_equal "010-1234-5678", user.phone
    assert_equal "hong@example.com", user.email
  end

  test "이메일은 공백 제거 후 소문자로 저장된다" do
    post contacts_path, params: valid_params(email: "  Hong@Example.COM ", name: " 홍길동 ")
    user = Contact.last.user
    assert_equal "hong@example.com", user.email
    assert_equal "홍길동", user.nickname
  end

  test "이메일을 입력하지 않으면 더미 이메일로 사용자가 생성된다" do
    assert_difference [ "Contact.count", "User.count" ], 1 do
      post contacts_path, params: valid_params(email: "")
    end
    assert_match(/\Adummy-\d+-\d{4}@jedaeroweb\.co\.kr\z/, Contact.last.user.email)
  end

  test "문의 내용은 선택 항목이다" do
    assert_difference "Contact.count", 1 do
      post contacts_path, params: valid_params(raw_content: "")
    end
  end

  test "이미 등록된 이메일이면 기존 사용자에 문의가 연결된다" do
    existing = User.create!(email: "hong@example.com", nickname: "기존", phone: "010-0000-0000", password: "password123")

    assert_no_difference "User.count" do
      assert_difference "Contact.count", 1 do
        post contacts_path, params: valid_params
      end
    end
    assert_equal existing, Contact.last.user
  end

  test "카운터 캐시가 증가한다" do
    post contacts_path, params: valid_params
    assert_equal 1, @category.reload.contacts_count
    assert_equal 1, Contact.last.user.contacts_count
  end

  # ---- 입력 오류 ----

  test "이름이 없으면 등록되지 않고 폼을 다시 보여준다" do
    assert_no_difference [ "Contact.count", "User.count" ] do
      post contacts_path, params: valid_params(name: "")
    end
    assert_response :unprocessable_content
    assert_select "#error_explanation"
    assert_select "form.contact-form"
  end

  test "전화번호가 없으면 등록되지 않는다" do
    assert_no_difference [ "Contact.count", "User.count" ] do
      post contacts_path, params: valid_params(phone: "")
    end
    assert_response :unprocessable_content
    assert_select "#error_explanation"
  end

  test "잘못된 이메일 형식이면 등록되지 않는다" do
    assert_no_difference [ "Contact.count", "User.count" ] do
      post contacts_path, params: valid_params(email: "not-an-email")
    end
    assert_response :unprocessable_content
  end

  test "분류가 없으면 문의가 등록되지 않는다" do
    assert_no_difference "Contact.count" do
      post contacts_path, params: valid_params(contact_category_id: "")
    end
    assert_response :unprocessable_content
  end

  test "실패 시 입력한 값이 폼에 유지된다" do
    post contacts_path, params: valid_params(phone: "")
    assert_select "input[name='contact[name]'][value='홍길동']"
    assert_select "textarea[name='contact[raw_content]']", text: /분양가 문의드립니다/
  end

  test "contact 파라미터가 없으면 400을 반환한다" do
    post contacts_path, params: {}
    assert_response :bad_request
  end

  test "운영 환경에서 로봇 확인에 실패하면 입력값을 유지한 채 폼을 다시 보여준다" do
    in_production(ContactsController, turnstile: false) do
      assert_no_difference [ "Contact.count", "User.count" ] do
        post contacts_path, params: valid_params
      end
      assert_response :unprocessable_content
      assert_select "input[name='contact[name]'][value='홍길동']"
    end
  end
end

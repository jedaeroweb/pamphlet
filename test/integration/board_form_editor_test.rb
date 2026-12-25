require "test_helper"

class BoardFormEditorTest < ActionDispatch::IntegrationTest
  test "에디터가 있는 작성 화면에서만 에디터 CSS 를 불러온다" do
    sign_in_as User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
    [new_blog_path, new_notice_path].each do |path|
      get path
      assert_response :success
      assert_select "trix-editor"
      assert_select "head link[rel=stylesheet][href*='trix']"
      assert_select "head link[rel=stylesheet][href*='actiontext']"
    end
    get blogs_path
    assert_select "head link[rel=stylesheet][href*='trix']", false
  end
end

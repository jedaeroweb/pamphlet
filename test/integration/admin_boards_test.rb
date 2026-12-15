require "test_helper"

# 게시판 관리: 네 게시판이 같은 틀(목록/상세/폼)을 쓰고 추가·수정·삭제가 된다
class AdminBoardsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
    @blog = Blog.new(blog_category: BlogCategory.create!(title: "소식"), user: @admin, title: "블로그 제목", content: "블로그 본문")
    @blog.build_blog_picture(picture: photo)
    @blog.save!
    @notice = Notice.create!(user: @admin, title: "공지 제목", content: "공지 본문")
    @gallery = Gallery.create!(gallery_category: GalleryCategory.create!(title: "현장"), title: "사진 제목", content: "사진 본문", photo: photo)
    @history = History.create!(user: @admin, year: 2026, month: 3, title: "약력 제목", content: "약력 본문")
    @records = [@notice, @blog, @gallery, @history]
    sign_in @admin, scope: :user
  end

  def photo
    Rack::Test::UploadedFile.new(Rails.root.join("test/fixtures/files/avatar.png"), "image/png")
  end

  test "목록, 상세, 추가, 수정 화면이 같은 틀로 나오고 빠진 번역이 없다" do
    @records.each do |record|
      get polymorphic_path([:admin, record.class])
      assert_response :success
      assert_select ".board-list .board-col-title a", record.title
      assert_select ".translation_missing", 0

      get polymorphic_path([:admin, record])
      assert_response :success
      assert_select ".board-detail h2", record.title
      assert_select ".board-detail-body", /본문/
      assert_select ".board-detail-actions form button"
      assert_select ".translation_missing", 0

      [new_polymorphic_path([:admin, record.class]), edit_polymorphic_path([:admin, record])].each do |path|
        get path
        assert_response :success
        assert_select ".board-detail form.board-edit-form input[type=checkbox][name$='[enable]']"
        assert_select ".translation_missing", 0
      end
    end
  end

  test "수정 화면에서 제목과 보임을 바꿀 수 있다" do
    @records.each do |record|
      patch polymorphic_path([:admin, record]), params: { record.model_name.param_key => { title: "바꾼 제목", enable: "0" } }
      assert_redirected_to polymorphic_path([:admin, record])
      assert_equal ["바꾼 제목", false], [record.reload.title, record.enable]
    end
  end

  test "제목이 비면 오류를 보여준다" do
    @records.each do |record|
      patch polymorphic_path([:admin, record]), params: { record.model_name.param_key => { title: "" } }
      assert_response :unprocessable_content
      assert_select "#error_explanation"
      post polymorphic_path([:admin, record.class]), params: { record.model_name.param_key => { title: "" } }
      assert_response :unprocessable_content
      assert_select "#error_explanation"
    end
  end

  test "블로그 사진을 새로 고르지 않고 수정하면 기존 사진이 남는다" do
    picture = @blog.blog_picture
    patch admin_blog_path(@blog), params: { blog: { title: "사진 유지", blog_picture_attributes: { id: picture.id } } }
    assert_redirected_to admin_blog_path(@blog)
    assert_equal picture, @blog.reload.blog_picture

    patch admin_blog_path(@blog), params: { blog: { blog_picture_attributes: { id: picture.id, picture: photo } } }
    assert_redirected_to admin_blog_path(@blog)
    assert_equal 1, BlogPicture.where(blog: @blog).count
  end

  test "삭제할 수 있다" do
    @records.each do |record|
      delete polymorphic_path([:admin, record])
      assert_not record.class.exists?(record.id)
    end
  end
end

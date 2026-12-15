require "test_helper"

# 블로그 / 공지사항 / 사진첩: admin=true 로그인이면 화면에서 바로 작성·수정·삭제
class BoardAdminCrudTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin  = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111",
                           password: "password123", admin: true)
    @member = User.create!(email: "member@example.com", nickname: "회원", phone: "010-2222-2222",
                           password: "password123")

    @blog_category = BlogCategory.create!(title: "분양소식")
    @blog = Blog.create!(blog_category: @blog_category, user: @admin, title: "블로그 글", content: "본문")

    @notice = Notice.create!(user: @admin, title: "공지사항 글", content: "본문")

    @gallery_category = GalleryCategory.create!(title: "현장사진")
    @gallery = Gallery.create!(gallery_category: @gallery_category, title: "사진 한 장", content: "설명",
                               photo: photo_upload)
  end

  def photo_upload
    Rack::Test::UploadedFile.new(Rails.root.join("test/fixtures/files/avatar.png"), "image/png")
  end

  # ---- 버튼 노출 ----

  test "비로그인 사용자에게는 작성·수정·삭제 버튼이 보이지 않는다" do
    assert_no_admin_buttons
  end

  test "일반회원에게는 작성·수정·삭제 버튼이 보이지 않는다" do
    sign_in @member, scope: :user
    assert_no_admin_buttons
  end

  def assert_no_admin_buttons
    get blogs_path
    assert_select ".board-actions", count: 0
    get blog_path(@blog)
    assert_select ".admin-post-buttons", count: 0
    get notices_path
    assert_select ".board-actions", count: 0
    get notice_path(@notice)
    assert_select ".admin-post-buttons", count: 0
    get gallery_path(@gallery)
    assert_select ".board-actions", count: 0
    assert_select ".admin-post-buttons", count: 0
  end

  test "admin 은 세 게시판 모두 같은 모양의 작성·수정·삭제 버튼을 본다" do
    sign_in @admin, scope: :user

    get blogs_path
    assert_select ".board-actions a.btn[href='#{new_blog_path}']"
    get blogs_path(list_type: "list")
    assert_select ".board-actions a.btn[href='#{new_blog_path}']"
    get blog_path(@blog)
    assert_select ".admin-post-buttons a.btn[href='#{edit_blog_path(@blog)}']"
    assert_select ".admin-post-buttons form[action='#{blog_path(@blog)}'][data-turbo-confirm] input[name=_method][value=delete]"

    get notices_path
    assert_select ".board-actions a.btn[href='#{new_notice_path}']"
    get notice_path(@notice)
    assert_select ".admin-post-buttons a.btn[href='#{edit_notice_path(@notice)}']"
    assert_select ".admin-post-buttons form[action='#{notice_path(@notice)}'][data-turbo-confirm]"

    get gallery_path(@gallery)
    assert_select ".board-actions a.btn[href='#{new_gallery_path(gallery_category_id: @gallery_category.id)}']"
    assert_select ".admin-post-buttons a.btn[href='#{edit_gallery_path(@gallery)}']"
    assert_select ".admin-post-buttons form[action='#{gallery_path(@gallery)}'][data-turbo-confirm]"
  end

  test "관리자 로그인 화면(/admins/login)으로 들어와도 admin=true 면 버튼이 보인다" do
    post user_session_path, params: { admin_login: true, user: { email: @admin.email, password: "password123" } }
    get blog_path(@blog)
    assert_select ".admin-post-buttons"
  end

  # ---- 권한 ----

  test "일반회원은 작성·수정·삭제할 수 없다" do
    sign_in @member, scope: :user

    get new_blog_path
    assert_redirected_to new_user_session_path
    patch blog_path(@blog), params: { blog: { title: "해킹" } }
    assert_equal "블로그 글", @blog.reload.title
    assert_no_difference("Notice.count") { delete notice_path(@notice) }
    assert_no_difference("Gallery.count") { delete gallery_path(@gallery) }
  end

  # ---- 블로그 ----

  test "admin 은 블로그를 작성·수정·삭제할 수 있다" do
    sign_in @admin, scope: :user

    get new_blog_path
    assert_response :success
    assert_difference("Blog.count", 1) do
      post blogs_path, params: { blog: { blog_category_id: @blog_category.id, title: "새 블로그", content: "내용" } }
    end
    blog = Blog.last
    assert_redirected_to blog_path(blog)
    assert_equal @admin.id, blog.user_id
    assert_nil blog.blog_picture

    get edit_blog_path(blog)
    assert_response :success
    patch blog_path(blog), params: { blog: { title: "고친 블로그" } }
    assert_redirected_to blog_path(blog)
    assert_equal "고친 블로그", blog.reload.title

    assert_difference("Blog.count", -1) { delete blog_path(blog) }
    assert_redirected_to blogs_path
  end

  test "블로그 사진을 올릴 수 있다" do
    sign_in @admin, scope: :user
    post blogs_path, params: { blog: { blog_category_id: @blog_category.id, title: "사진 블로그", content: "내용",
                                       blog_picture_attributes: { picture: photo_upload } } }
    assert Blog.last.blog_picture.present?
  end

  # ---- 공지사항 ----

  test "admin 은 공지사항을 작성·수정·삭제할 수 있다" do
    sign_in @admin, scope: :user

    get new_notice_path
    assert_response :success
    assert_difference("Notice.count", 1) do
      post notices_path, params: { notice: { title: "새 공지사항", content: "내용", enable: "1" } }
    end
    notice = Notice.last
    assert_redirected_to notice_path(notice)

    get edit_notice_path(notice)
    assert_response :success
    patch notice_path(notice), params: { notice: { title: "고친 공지사항" } }
    assert_equal "고친 공지사항", notice.reload.title

    assert_difference("Notice.count", -1) { delete notice_path(notice) }
    assert_redirected_to notices_path
  end

  # ---- 사진첩 ----

  test "admin 은 사진첩을 작성·수정·삭제할 수 있다" do
    sign_in @admin, scope: :user

    get new_gallery_path(gallery_category_id: @gallery_category.id)
    assert_response :success
    assert_select "select[name='gallery[gallery_category_id]'] option[selected][value='#{@gallery_category.id}']"
    assert_difference("Gallery.count", 1) do
      post galleries_path, params: { gallery: { gallery_category_id: @gallery_category.id, title: "새 사진입니다",
                                                content: "설명", photo: photo_upload } }
    end
    gallery = Gallery.last
    assert_redirected_to gallery_url(gallery)

    get edit_gallery_path(gallery)
    assert_response :success
    patch gallery_path(gallery), params: { gallery: { title: "고친 사진입니다" } }
    assert_equal "고친 사진입니다", gallery.reload.title

    assert_difference("Gallery.count", -1) { delete gallery_path(gallery) }
    assert_redirected_to galleries_url(gallery_category_id: @gallery_category.id)
  end
end

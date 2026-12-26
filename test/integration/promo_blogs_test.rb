require "test_helper"
require Rails.root.join("db/seeds/promo_blogs")

# 데모 소개 블로그 글 (db/seeds/promo_blogs.rb) 과 글 본문 서식
class PromoBlogsTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(id: 1, email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111",
                         password: "password123", admin: true)
    @category = BlogCategory.create!(title: "상세소개")
  end

  test "1번 글을 덮어쓰고 여러 번 실행해도 3개뿐이다" do
    Blog.create!(id: 1, user: @user, blog_category: @category, title: "예전 글", content: "예전 본문")
    2.times { PromoBlogs.upsert! }

    assert_equal PromoBlogs::POSTS.pluck(:title).sort, Blog.pluck(:title).sort
    assert_equal PromoBlogs::POSTS.first[:title], Blog.find(1).title
    assert_equal 3, BlogPicture.count
  end

  test "소제목과 목록이 보이고 h1 은 제목 하나뿐이며, 데모에서도 글 설명이 검색 설명으로 나온다" do
    demo, ENV["DEMO"] = ENV["DEMO"], "true"
    PromoBlogs.upsert!.each do |blog|
      get blog_path(blog)
      assert_response :success
      assert_select "h1", 1
      assert_select ".post-body h2"
      assert_equal blog.description, css_select("meta[name=description]").first["content"]
    end
  ensure
    ENV["DEMO"] = demo
  end

  test "본문의 스크립트는 지우고, 태그 없는 글은 줄바꿈을 살린다" do
    unsafe = Blog.create!(user: @user, blog_category: @category, title: "위험한 글", content: "<div onclick='x()'>본문<script>x()</script></div>")
    get blog_path(unsafe)
    assert_select ".post-body script", false
    assert_select ".post-body [onclick]", false

    plain = Blog.create!(user: @user, blog_category: @category, title: "일반 글", content: "첫 줄\n둘째 줄")
    get blog_path(plain)
    assert_select ".post-body br", 1
  end
end

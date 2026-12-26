require "test_helper"
require Rails.root.join("db/seeds/promo_notices")

# 데모 공지사항 (db/seeds/promo_notices.rb)
class PromoNoticesTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(id: 1, email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111",
                         password: "password123", admin: true)
  end

  test "1번 공지를 덮어쓰고 여러 번 실행해도 3개뿐이다" do
    Notice.create!(id: 1, user: @user, title: "예전 공지", content: "예전 본문")
    2.times { PromoNotices.upsert! }

    assert_equal PromoNotices::POSTS.pluck(:title).sort, Notice.pluck(:title).sort
    assert_equal PromoNotices::POSTS.first[:title], Notice.find(1).title
  end

  test "서식이 보이고, 데모에서도 공지마다 본문 첫 문단이 검색 설명으로 나온다" do
    demo, ENV["DEMO"] = ENV["DEMO"], "true"
    descriptions = PromoNotices.upsert!.map do |notice|
      get notice_path(notice)
      assert_response :success
      assert_select "h1", 1
      assert_select ".post-body h2"
      assert_select ".post-body li"
      description = css_select("meta[name=description]").first["content"]
      assert description.start_with?(notice.content.to_plain_text.squish.first(40))
      description
    end
    assert_equal descriptions.uniq, descriptions
  ensure
    ENV["DEMO"] = demo
  end
end

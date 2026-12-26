require "test_helper"

# 관리자 첫 화면(대시보드)의 집계
class AdminDashboardTest < ActionDispatch::IntegrationTest
  setup do
    @admin = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111", password: "password123", admin: true)
    sign_in_as @admin
  end

  def view!(post, ip, at = Time.current)
    Impression.create!(impressionable_type: post.class.name, impressionable_id: post.id, action_name: "show", ip_address: ip, created_at: at)
  end

  test "데이터가 없어도 열린다" do
    get admin_root_path
    assert_response :success
    assert_select ".dash-tile", 4
    assert_select ".dash-plot", 0
    assert_select ".dash-empty", 4
  end

  test "문의, 고객, 조회수, 글 수를 센다" do
    customer = User.create!(email: "guest@example.com", nickname: "홍길동", phone: "010-2222-2222", password: "password123")
    category = ContactCategory.create!(title: "방문")
    Contact.create!(user: customer, contact_category: category, content: "문의")
    Contact.create!(user: customer, contact_category: category, content: "예전 문의", created_at: 10.days.ago)
    Contact.create!(user: customer, contact_category: category, content: "숨긴 문의", enable: false)
    notice = Notice.create!(user: @admin, title: "인기 공지", content: "본문")
    hidden = Notice.create!(user: @admin, title: "숨긴 공지", content: "본문", enable: false)
    2.times { view!(notice, "10.0.0.1") }
    view!(notice, "10.0.0.2", 1.day.ago)
    view!(hidden, "10.0.0.3")

    get admin_root_path
    assert_response :success
    assert_equal %w[2 1 3 1], css_select(".dash-tile-value").map(&:text)
    assert_select ".dash-recent li", 2
    assert_select ".dash-popular li", 1
    assert_select ".dash-popular li .text", "인기 공지"
    assert_select ".dash-popular li .num", "2"
    assert_select ".dash-contents a.btn", 4
    assert_select ".translation_missing", 0
  end

  test "날짜는 서울 시간으로 나누고 14일보다 오래된 것은 뺀다" do
    travel_to Time.zone.local(2026, 12, 26, 9) do
      notice = Notice.create!(user: @admin, title: "공지 제목", content: "본문")
      view!(notice, "10.0.0.1", Time.zone.local(2026, 12, 26, 0, 30))
      view!(notice, "10.0.0.1", Time.zone.local(2026, 12, 25, 23, 30))
      view!(notice, "10.0.0.1", Time.zone.local(2026, 12, 12, 23, 59))
      views = Dashboard.new.daily_views

      assert_equal 14, views.size
      assert_equal [Date.new(2026, 12, 13), Date.new(2026, 12, 26)], [views.keys.first, views.keys.last]
      assert_equal 2, views.values.sum
      assert_equal [1, 1], views.values.last(2)
    end
  end
end

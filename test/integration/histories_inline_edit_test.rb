require "test_helper"

class HistoriesInlineEditTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin  = User.create!(email: "admin@example.com", nickname: "관리자", phone: "010-1111-1111",
                           password: "password123", admin: true)
    @member = User.create!(email: "member@example.com", nickname: "회원", phone: "010-2222-2222",
                           password: "password123")
    @history = History.create!(user_id: @admin.id, year: 2020, month: 3, title: "분양 6팀 합류", content: "내용")
    @other   = History.create!(user_id: @admin.id, year: 2020, month: 5, title: "다른 연혁", content: "")
  end

  def frame_headers
    { "Turbo-Frame" => ActionView::RecordIdentifier.dom_id(@history) }
  end

  def stream_headers
    { "Accept" => "text/vnd.turbo-stream.html, text/html" }
  end

  test "비로그인 사용자에게는 수정 버튼이 보이지 않는다" do
    get histories_path
    assert_response :success
    assert_select "turbo-frame##{ActionView::RecordIdentifier.dom_id(@history)} .history-card"
    assert_select ".history-admin", count: 0
  end

  test "admin 이 아닌 회원은 수정할 수 없다" do
    sign_in @member, scope: :user
    get histories_path
    assert_select ".history-admin", count: 0

    get edit_history_path(@history)
    assert_redirected_to new_user_session_path

    patch history_path(@history), params: { history: { title: "해킹" } }
    assert_equal "분양 6팀 합류", @history.reload.title
  end

  test "admin 은 카드에서 수정 버튼과 더블클릭 수정이 가능하다" do
    sign_in @admin, scope: :user
    get histories_path
    assert_select ".history-card.is-editable[data-controller=history-edit]"
    assert_select "a[href='#{edit_history_path(@history)}'][data-history-edit-target=editLink]"
  end

  test "관리자 로그인 화면(/admins/login)으로 들어와도 admin=true 면 수정할 수 있다" do
    post user_session_path, params: { admin_login: true, user: { email: @admin.email, password: "password123" } }
    get histories_path
    assert_select ".history-admin", count: 2
  end

  test "수정 버튼을 누르면 프레임 안에 수정 폼이 온다" do
    sign_in @admin, scope: :user
    get edit_history_path(@history), headers: frame_headers
    assert_response :success
    assert_select "turbo-frame##{ActionView::RecordIdentifier.dom_id(@history)} form.history-edit-form" do
      assert_select "input[name='history[title]'][value=?]", "분양 6팀 합류"
      assert_select "a[href='#{history_path(@history)}'][data-history-edit-target=cancelLink]"
    end
    assert_select "header#site-header", count: 0 # 가벼운 프레임 레이아웃
  end

  test "취소하면 카드가 다시 온다" do
    sign_in @admin, scope: :user
    get history_path(@history), headers: frame_headers
    assert_response :success
    assert_select "turbo-frame##{ActionView::RecordIdentifier.dom_id(@history)} .history-card .history-title", "분양 6팀 합류"
  end

  test "저장하면 해당 카드만 바뀐다" do
    sign_in @admin, scope: :user
    patch history_path(@history), params: { history: { year: 2020, month: 4, title: "새 제목", content: "새 내용" } },
                                  headers: stream_headers
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, %(action="replace")
    assert_includes response.body, "새 제목"
    assert_includes response.body, "is-updated"
    @history.reload
    assert_equal ["새 제목", 4, "새 내용"], [@history.title, @history.month, @history.content]
  end

  test "연도를 바꾸면 목록을 새로 그린다" do
    sign_in @admin, scope: :user
    patch history_path(@history), params: { history: { year: 2021, title: "새 제목" } }, headers: stream_headers
    assert_includes response.body, %(action="refresh")
    refute_includes response.body, "request-id"
    assert_equal 2021, @history.reload.year
  end

  test "검증 실패 시 프레임 안에 오류와 폼을 다시 보여준다" do
    sign_in @admin, scope: :user
    patch history_path(@history), params: { history: { title: "" } }, headers: stream_headers.merge(frame_headers)
    assert_response :unprocessable_content
    assert_select "turbo-frame##{ActionView::RecordIdentifier.dom_id(@history)} form.history-edit-form .alert-danger"
    assert_equal "분양 6팀 합류", @history.reload.title
  end

  test "삭제하면 카드만 사라지고, 연도의 마지막 항목이면 새로 그린다" do
    sign_in @admin, scope: :user
    delete history_path(@history), headers: stream_headers
    assert_includes response.body, %(action="remove")

    delete history_path(@other), headers: stream_headers
    assert_includes response.body, %(action="refresh")
    assert_equal 0, History.count
  end

  # ---- 새로 작성 (edit in place) ----

  test "admin 에게만 새 연혁 추가 버튼이 보인다" do
    get histories_path
    assert_select "turbo-frame#new_history", count: 0

    sign_in @admin, scope: :user
    get histories_path
    assert_select "turbo-frame#new_history a.history-new-entry[href='#{new_history_path}']"
  end

  test "추가 버튼을 누르면 프레임 안에 작성 폼이 온다 (올해가 기본값)" do
    sign_in @admin, scope: :user
    get new_history_path, headers: { "Turbo-Frame" => "new_history" }
    assert_response :success
    assert_select "turbo-frame#new_history form.history-edit-form[action='#{histories_path}']" do
      assert_select "select[name='history[year]'] option[selected][value='#{Date.current.year}']"
      assert_select "a[href='#{histories_path}'][data-history-edit-target=cancelLink]"
    end
  end

  test "취소하면 추가 버튼으로 돌아온다" do
    sign_in @admin, scope: :user
    get histories_path, headers: { "Turbo-Frame" => "new_history" }
    assert_select "turbo-frame#new_history a.history-new-entry"
  end

  test "추가하면 목록을 새로 그리고 새 항목을 강조한다" do
    sign_in @admin, scope: :user
    assert_difference -> { History.count }, 1 do
      post histories_path, params: { history: { year: 2019, month: 7, title: "새 연혁", content: "설명" } },
                           headers: stream_headers
    end
    assert_includes response.body, %(action="refresh")
    created = History.last
    assert_equal @admin.id, created.user_id

    get histories_path
    assert_select "turbo-frame##{ActionView::RecordIdentifier.dom_id(created)} .history-card.is-updated"
    assert_select ".history-card.is-updated", count: 1
  end

  test "추가 검증 실패 시 프레임 안에 오류를 보여준다" do
    sign_in @admin, scope: :user
    assert_no_difference -> { History.count } do
      post histories_path, params: { history: { year: 2019, title: "" } },
                           headers: stream_headers.merge("Turbo-Frame" => "new_history")
    end
    assert_response :unprocessable_content
    assert_select "turbo-frame#new_history form.history-edit-form .alert-danger"
  end

  test "admin 이 아니면 추가할 수 없다" do
    sign_in @member, scope: :user
    assert_no_difference -> { History.count } do
      post histories_path, params: { history: { year: 2019, title: "x" } }
    end
    assert_redirected_to new_user_session_path
  end
end

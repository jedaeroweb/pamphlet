module SessionTestHelper
  # 로그인 화면을 거치지 않고 로그인된 상태로 만든다
  def sign_in_as(user)
    session = user.sessions.create!
    ActionDispatch::TestRequest.create.cookie_jar.tap do |jar|
      jar.signed[:session_id] = session.id
      cookies["session_id"] = jar[:session_id]
    end
  end
end

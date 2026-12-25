# DEMO=true 이면 안내 팝업을 띄우고, 검색·공유 정보를 무료 제작 안내로 바꾸고(MetaTagsHelper),
# 회원·관리자 로그인 폼에 1번 유저를 미리 채운다. 비밀번호가 화면에 그대로 드러나므로 공개해도 되는 서버에서만 켠다
module DemoHelper
  extend self

  # db/seeds.rb 의 1번 유저 (admin=true)
  DEMO_USER_ID = 1
  DEMO_PASSWORD = 'a12345'

  def demo?
    ENV['DEMO'].to_s.strip.casecmp?('true')
  end

  # 모든 데모 로그인에 쓰는 계정. 데모가 아니거나 1번 유저가 관리자가 아니면 nil
  def demo_user
    User.find_by(id: DEMO_USER_ID, admin: true) if demo?
  end

  def demo_password
    DEMO_PASSWORD if demo_user
  end
end

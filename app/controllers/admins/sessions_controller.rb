class Admins::SessionsController < Users::SessionsController
  layout 'admin/login'
  # 관리자가 아닌 회원으로 로그인해 있어도 관리자 로그인 화면은 볼 수 있다
  skip_before_action :require_no_authentication, only: :new
  # 이미 admin=true 회원으로 로그인해 있으면 로그인 화면 없이 관리자 화면으로
  before_action -> { redirect_to admin_root_path if admin_signed_in? }, only: :new

  private

  def admin_login?
    true
  end

  # 로그아웃 후 이동할 경로
  def after_sign_out_path
    new_admin_session_path  # /admins/login
  end
end

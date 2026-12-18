class Users::SessionsController < ApplicationController
  layout 'login'
  before_action :require_no_authentication, only: [:new, :create]
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to login_path, alert: '로그인 시도가 너무 많습니다. 잠시 후 다시 시도해주세요.' }

  def new
    @user = User.new
  end

  def create
    login = params.permit(user: [:email, :password, :remember_me]).fetch(:user, {})
    user = User.authenticate_by(email: login[:email], password: login[:password])

    if user
      start_new_session_for(user, remember: login[:remember_me] == '1')
      redirect_to after_sign_in_path, notice: t('authentication.signed_in')
    else
      redirect_to login_path, alert: '로그인 실패했습니다. 다시 시도해주세요.'
    end
  end

  def destroy
    message = user_signed_in? ? 'authentication.signed_out' : 'authentication.already_signed_out'
    terminate_session
    redirect_to after_sign_out_path, notice: t(message), status: :see_other
  end

  private

  # 관리자 로그인 화면에서 로그인했는지 확인
  def admin_login?
    params[:admin_login].present?
  end

  def after_sign_in_path
    admin_login? && admin_signed_in? ? admin_root_path : root_path
  end

  def login_path
    admin_login? ? new_admin_session_path : new_user_session_path
  end

  def after_sign_out_path
    root_path
  end
end

class Users::PasswordsController < ApplicationController
  layout 'login'
  before_action :require_no_authentication
  before_action :set_user_by_token, only: [:edit, :update]
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to login_path, alert: '요청이 너무 많습니다. 잠시 후 다시 시도해주세요.' }
  helper_method :reset_path

  def new
    @user = User.new
  end

  # 가입된 이메일인지 알 수 없도록 항상 같은 안내를 보여준다
  def create
    email = params.permit(user: [:email]).dig(:user, :email)
    user = User.find_by(email: email) if email.present?
    PasswordsMailer.reset(user).deliver_later if user
    redirect_to login_path, notice: t('authentication.password_sent')
  end

  def edit
  end

  def update
    attributes = params.require(:user).permit(:password, :password_confirmation)

    if attributes[:password].blank?
      @user.errors.add(:password, :blank)
      render :edit, status: :unprocessable_content
    elsif @user.update(attributes)
      start_new_session_for(@user)
      redirect_to after_sign_in_path, notice: t('authentication.password_updated')
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_user_by_token
    @token = params[:reset_password_token].to_s
    @user = User.find_by_password_reset_token(@token)
    redirect_to login_path, alert: t('authentication.password_no_token') unless @user
  end

  def login_path
    new_user_session_path
  end

  def reset_path
    user_password_path
  end
end

# Rails 8 기본 인증(세션 레코드 + 서명된 쿠키). 공개 화면이 대부분이라 로그인은 필요한 곳에서만 authenticate_user! 로 요구한다.
module Authentication
  extend ActiveSupport::Concern

  REMEMBER_FOR = 2.weeks

  included do
    helper_method :current_user, :user_signed_in?
  end

  private

  def current_user
    Current.session ||= find_session_by_cookie
    Current.session&.user
  end

  def user_signed_in?
    current_user.present?
  end

  def find_session_by_cookie
    id = cookies.signed[:session_id]
    Session.find_by(id: id) if id
  end

  def authenticate_user!
    return if user_signed_in?

    message = t('authentication.unauthenticated')
    if request.format.json?
      render json: { error: message }, status: :unauthorized
    else
      session[:return_to] = request.fullpath if request.get?
      redirect_to new_user_session_path, alert: message
    end
  end

  # 로그인/회원가입/비밀번호 찾기 화면은 로그인한 사람에게 필요 없다
  def require_no_authentication
    redirect_to after_sign_in_path, alert: t('authentication.already_authenticated') if user_signed_in?
  end

  def after_sign_in_path
    root_path
  end

  def start_new_session_for(user, remember: false)
    # 세션 고정 공격 방지
    reset_session
    session[:locale] = I18n.locale.to_s if I18n.locale != I18n.default_locale
    Current.session = user.sessions.create!(ip_address: request.remote_ip, user_agent: request.user_agent)
    cookie = { value: Current.session.id, httponly: true, same_site: :lax }
    cookie[:expires] = REMEMBER_FOR.from_now if remember
    cookies.signed[:session_id] = cookie
  end

  def terminate_session
    Current.session&.destroy
    Current.session = nil
    cookies.delete(:session_id)
    reset_session
  end
end

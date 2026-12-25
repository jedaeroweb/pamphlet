class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    # 메일의 링크도 받는 사람이 쓰던 언어로 열리게 한다 (기본 언어는 주소에 붙이지 않음)
    locale = I18n.locale unless I18n.locale == I18n.default_locale
    token = user.password_reset_token
    @url = user.admin? ? edit_admin_password_url(reset_password_token: token, locale: locale) : edit_user_password_url(reset_password_token: token, locale: locale)
    mail to: user.email, subject: t('authentication.mail_subject')
  end
end

class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    token = user.password_reset_token
    @url = user.admin? ? edit_admin_password_url(reset_password_token: token) : edit_user_password_url(reset_password_token: token)
    mail to: user.email, subject: t('authentication.mail_subject')
  end
end

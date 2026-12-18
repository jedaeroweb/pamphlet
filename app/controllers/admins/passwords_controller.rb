class Admins::PasswordsController < Users::PasswordsController
  layout 'admin/login'

  private

  def after_sign_in_path
    admin_signed_in? ? admin_root_path : root_path
  end

  def login_path
    new_admin_session_path
  end

  def reset_path
    admin_password_path
  end
end

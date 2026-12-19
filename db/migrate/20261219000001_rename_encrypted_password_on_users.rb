# Devise -> has_secure_password. 둘 다 bcrypt 라서 기존 비밀번호는 그대로 쓸 수 있다.
class RenameEncryptedPasswordOnUsers < ActiveRecord::Migration[8.1]
  def change
    rename_column :users, :encrypted_password, :password_digest
  end
end

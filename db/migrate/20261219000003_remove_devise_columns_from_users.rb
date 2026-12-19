# Devise 가 쓰던 컬럼. 로그인 기록(시각, IP)은 이제 sessions 테이블에 남는다.
class RemoveDeviseColumnsFromUsers < ActiveRecord::Migration[8.1]
  def change
    remove_index :users, :reset_password_token, unique: true
    remove_column :users, :reset_password_token, :string, limit: 150
    remove_column :users, :reset_password_sent_at, :datetime, precision: nil
    remove_column :users, :remember_created_at, :datetime, precision: nil
    remove_column :users, :sign_in_count, :integer, default: 0
    remove_column :users, :current_sign_in_at, :datetime, precision: nil
    remove_column :users, :last_sign_in_at, :datetime, precision: nil
    remove_column :users, :current_sign_in_ip, :string
    remove_column :users, :last_sign_in_ip, :string
  end
end

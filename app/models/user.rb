class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :trackable, :validatable
  validates_presence_of :nickname, :phone
  validates_uniqueness_of :email
  has_many :notice, :dependent=> :destroy
  has_many :blog, :dependent=> :destroy
  has_many :contacts, dependent: :destroy
  has_one :user_picture, dependent: :destroy
  accepts_nested_attributes_for :user_picture, allow_destroy: true, reject_if: :all_blank

  def remember_me
    super || false
  end

  # 이메일을 입력하지 않은 고객용 자동 주소 (email 은 필수·유일이라 비워 둘 수 없다)
  def self.dummy_email
    "dummy-#{Time.now.to_i}-#{rand(1000..9999)}@jedaeroweb.co.kr"
  end

  def dummy_email?
    email.to_s.match?(/\Adummy-\d+-\d{4}@/)
  end

  def admin?
    admin
  end
end

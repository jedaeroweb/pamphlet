class User < ApplicationRecord
  MINIMUM_PASSWORD_LENGTH = 4

  has_secure_password reset_token: { expires_in: 6.hours }
  # 폼에서만 쓰는 값 (DB 컬럼 아님)
  attr_accessor :current_password, :remember_me

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true
  validates :email, format: { with: /\A[^@\s]+@[^@\s]+\z/ }, allow_blank: true, if: :will_save_change_to_email?
  validates :password, length: { minimum: MINIMUM_PASSWORD_LENGTH }, allow_blank: true
  # 새 비밀번호 확인만 입력한 경우
  validates :password, presence: true, on: :update, if: -> { password_confirmation.present? }
  validates_presence_of :nickname, :phone
  validates_uniqueness_of :email
  has_many :sessions, dependent: :destroy
  has_many :notice, :dependent=> :destroy
  has_many :blog, :dependent=> :destroy
  has_many :contacts, dependent: :destroy
  has_one :user_picture, dependent: :destroy
  accepts_nested_attributes_for :user_picture, allow_destroy: true, reject_if: :all_blank

  # 비밀번호가 바뀌면 다른 기기의 로그인은 모두 푼다
  after_update :destroy_other_sessions, if: :saved_change_to_password_digest?

  # 현재 비밀번호가 맞을 때만 저장한다. 새 비밀번호를 비워 두면 비밀번호는 바꾸지 않는다.
  def update_with_password(attributes)
    attributes = attributes.to_h.symbolize_keys
    current = attributes.delete(:current_password)
    if attributes[:password].blank?
      attributes.delete(:password)
      attributes.delete(:password_confirmation) if attributes[:password_confirmation].blank?
    end

    confirmed = authenticate(current.to_s)
    assign_attributes(attributes)
    return save if confirmed

    valid?
    errors.add(:current_password, current.blank? ? :blank : :invalid)
    false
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

  # 비밀번호가 로그인 폼에 공개된 계정 (DEMO=true 일 때만)
  def demo?
    email.present? && [DemoHelper.demo_account(:user, :login), DemoHelper.demo_account(:admin, :login)].include?(email)
  end

  private

  def destroy_other_sessions
    sessions.where.not(id: Current.session&.id).destroy_all
  end
end

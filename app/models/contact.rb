class Contact < ActiveRecord::Base
  attr_accessor :name, :phone, :raw_content
  attr_reader :email
  has_rich_text :content

  belongs_to :user, :counter_cache => true
  belongs_to :contact_category, :counter_cache => true

  # 비로그인 문의(폼에서 연락처를 직접 입력)에서만 확인. 이메일은 선택 항목
  with_options on: :guest do
    validates :name, presence: true
    validates :phone, presence: true
    validates :email, format: { with: /\A[^@\s]+@[^@\s]+\z/ }, allow_blank: true
  end

  # 복사해 붙여 넣을 때 딸려 온 앞뒤 공백 때문에 형식 오류가 나지 않도록 제거
  def email=(value)
    @email = value&.strip
  end
end

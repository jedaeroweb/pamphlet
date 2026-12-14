class History < ActiveRecord::Base
  belongs_to :user, optional: true
  validates_presence_of :year, :title
end

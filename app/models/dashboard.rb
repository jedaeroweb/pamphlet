# 관리자 첫 화면(admin/home)에 보여줄 집계
class Dashboard
  DAYS = 14
  RECENT = 7.days
  LIST_SIZE = 5
  CONTENTS = [Blog, Gallery, Notice, History].freeze

  Content = Struct.new(:model, :visible, :hidden, keyword_init: true)

  def contacts
    Contact.where(enable: true)
  end

  # 고객 목록(admin/users)과 같은 조건
  def customers
    User.where(enable: true, admin: false)
  end

  def recent_count(scope)
    scope.where(created_at: RECENT.ago..).count
  end

  def recent_contacts
    contacts.includes(:user, :contact_category).order(id: :desc).limit(LIST_SIZE)
  end

  # { 날짜 => 건수 }, 오래된 날부터 오늘까지. 없는 날은 0
  def daily_contacts
    @daily_contacts ||= daily(contacts)
  end

  def daily_views
    @daily_views ||= daily(Impression.where(action_name: 'show'))
  end

  # 조회수가 많은 공개 글 [[글, 조회수], ...]. 조회수는 글 화면처럼 같은 IP 를 한 번만 센다
  def popular_posts
    [Blog, Notice].flat_map { |model|
      counts = Impression.where(impressionable_type: model.name, impressionable_id: model.where(enable: true).select(:id))
                         .group(:impressionable_id).order(Arel.sql('COUNT(DISTINCT ip_address) DESC')).limit(LIST_SIZE)
                         .distinct.count(:ip_address)
      posts = model.where(id: counts.keys).index_by(&:id)
      counts.map { |id, count| [posts[id], count] }
    }.sort_by { |post, count| [-count, -post.created_at.to_i] }.first(LIST_SIZE)
  end

  def contents
    @contents ||= CONTENTS.map do |model|
      counts = model.group(:enable).count
      Content.new(model: model, visible: counts.fetch(true, 0), hidden: counts.fetch(false, 0))
    end
  end

  private

  # 날짜 함수는 DB 마다 다르고 시간대도 맞춰야 해서, 시각만 가져와 여기서 센다
  def daily(scope)
    first = Time.zone.today - (DAYS - 1)
    counts = scope.where(created_at: first.beginning_of_day..).pluck(:created_at).map { |time| time.in_time_zone.to_date }.tally
    (first..Time.zone.today).index_with { |date| counts.fetch(date, 0) }
  end
end

namespace :demo do
  desc "데모 소개 블로그 글 3개를 넣거나 되돌림 (1번 글은 덮어씀)"
  task blogs: :environment do
    require Rails.root.join("db/seeds/promo_blogs")
    PromoBlogs.upsert!.each { |blog| puts "Blog##{blog.id}: #{blog.title}" }
  end

  desc "데모 공지사항 3개를 넣거나 되돌림 (1번 공지는 덮어씀)"
  task notices: :environment do
    require Rails.root.join("db/seeds/promo_notices")
    PromoNotices.upsert!.each { |notice| puts "Notice##{notice.id}: #{notice.title}" }
  end
end

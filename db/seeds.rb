User.create!(id: 1, email:'user1@jedaeroweb.co.kr',:nickname=>'관리자', phone: '031-204-3410', :password => 'a12345', :password_confirmation => 'a12345', user_picture_attributes: { picture: File.open(Rails.root.join("app", "assets", "images", "1.webp")) },:admin=>true)
User.create!(id: 2, email:'user2@jedaeroweb.co.kr',:nickname=>'잠자는사자', phone: '031-204-3410', :password => 'a12345', :password_confirmation => 'a12345', user_picture_attributes: { picture: File.open(Rails.root.join("app", "assets", "images", "2.webp")) })

GalleryCategory.create!(title: 'A,B,C,D 타입')
GalleryCategory.create!(title: 'E,F 타입')
GalleryCategory.create!(title: 'G 타입')

Gallery.create!(gallery_category_id: 1, title: 'A타입 전경', content: 'A타입 전경',photo: File.open(Rails.root.join("app", "assets", "images", "1.webp")))
Gallery.create!(gallery_category_id: 1, title: 'B타입 전경', content: 'B타입 전경',photo: File.open(Rails.root.join("app", "assets", "images", "2.webp")))
Gallery.create!(gallery_category_id: 1, title: 'C타입 전경', content: 'C타입 전경',photo: File.open(Rails.root.join("app", "assets", "images", "3.webp")))
Gallery.create!(gallery_category_id: 1, title: 'D타입 전경', content: 'D타입 전경',photo: File.open(Rails.root.join("app", "assets", "images", "4.webp")))
Gallery.create!(gallery_category_id: 2, title: 'E타입 전경', content: 'E타입 전경',photo: File.open(Rails.root.join("app", "assets", "images", "1.webp")))
Gallery.create!(gallery_category_id: 2, title: 'F타입 전경', content: 'F타입 전경',photo: File.open(Rails.root.join("app", "assets", "images", "2.webp")))
Gallery.create!(gallery_category_id: 3, title: 'G타입 전경1', content: 'G타입 전경1',photo: File.open(Rails.root.join("app", "assets", "images", "3.webp")))
Gallery.create!(gallery_category_id: 3, title: 'G타입 전경2', content: 'G타입 전경2',photo: File.open(Rails.root.join("app", "assets", "images", "4.webp")))

ContactCategory.create!(title: '투자')
ContactCategory.create!(title: '거주')

BlogCategory.create!(id: 1, title: '상세소개')
BlogCategory.create!(id: 2, title: '주변환경')
BlogCategory.create!(id: 3, title: '현장모습')
BlogCategory.create!(id: 4, title: 'A~D Type')
BlogCategory.create!(id: 5, title: 'EF Type')
BlogCategory.create!(id: 6, title: 'G Type')
BlogCategory.create!(id: 7, title: '영통역')
BlogCategory.create!(id: 8, title: '반달공원')

# 데모 소개 글 3개 (내용은 db/seeds/promo_blogs.rb)
require Rails.root.join('db/seeds/promo_blogs')
PromoBlogs.upsert!

# 데모 공지사항 3개 (내용은 db/seeds/promo_notices.rb)
require Rails.root.join('db/seeds/promo_notices')
PromoNotices.upsert!

History.create!(id: 1, user_id: 1, title: '영업시작' , year: 2014, month: 4, content: 'asdgsadgasdgasdg' )
 
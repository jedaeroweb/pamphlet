xml.instruct! :xml, version: '1.0', encoding: 'UTF-8'
xml.urlset xmlns: 'http://www.sitemaps.org/schemas/sitemap/0.9' do
  # 고정 페이지
  [root_url, intro_index_url, histories_url, locations_url, galleries_url, blogs_url, notices_url, new_contact_url].each do |url|
    xml.url { xml.loc url }
  end

  # 게시글
  [@blogs, @notices, @galleries].each do |records|
    records.each do |record|
      xml.url do
        xml.loc polymorphic_url(record)
        xml.lastmod record.updated_at.to_date.iso8601
      end
    end
  end
end

xml.instruct! :xml, version: '1.0'
xml.rss version: '2.0', 'xmlns:atom': 'http://www.w3.org/2005/Atom', 'xmlns:dc': 'http://purl.org/dc/elements/1.1/' do
  xml.channel do
    xml.title seo_site_name
    xml.link root_url
    xml.description demo? ? t('demo.seo.description') : @meta_description
    xml.language I18n.locale.to_s
    xml.tag! 'atom:link', href: feed_url(format: :rss), rel: 'self', type: 'application/rss+xml'

    @blogs.each do |blog|
      xml.item do
        xml.title blog.title
        xml.link blog_url(blog)
        xml.guid blog_url(blog), isPermaLink: 'true'
        xml.pubDate blog.created_at.rfc2822
        xml.tag! 'dc:creator', blog.user.nickname

        image = absolute_url(blog.blog_picture&.picture&.large_thumb&.url)
        body  = simple_format(h(blog.content.to_plain_text))
        body  = tag.p(image_tag(image, alt: blog.title)) + body if image
        xml.description body
      end
    end
  end
end

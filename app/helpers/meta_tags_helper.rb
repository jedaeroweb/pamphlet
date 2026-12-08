module MetaTagsHelper
  META_DESCRIPTION_LENGTH = 160

  # 레이아웃에서 display_meta_tags 직전에 호출.
  # 액션에서 정한 @title / @meta_description / @meta_image / @og_type 을 반영한다.
  def apply_default_meta_tags
    title       = @title.presence || t(:default_title)
    description = meta_description_text(@meta_description)
    canonical   = canonical_url_for_current_page
    image       = @meta_image.presence || image_url('intro1.jpg')

    set_meta_tags(
      site: t(:application_name),
      title: title,
      description: description,
      keywords: @meta_keywords,
      separator: t(:title_separator),
      reverse: true,
      canonical: canonical,
      noindex: seo_noindex?,
      follow: true,
      viewport: 'width=device-width, initial-scale=1',
      og: {
        title: title,
        description: description,
        url: canonical,
        image: image,
        type: @og_type.presence || 'website',
        site_name: t(:application_name),
        locale: { 'ko' => 'ko_KR', 'en' => 'en_US', 'ja' => 'ja_JP', 'zh-CN' => 'zh_CN' }.fetch(I18n.locale.to_s, I18n.locale.to_s)
      },
      twitter: {
        card: 'summary_large_image',
        title: title,
        description: description,
        image: image
      }
    )
  end

  # 본문(HTML / ActionText 포함)을 검색 결과용 한 줄 설명으로
  def meta_description_text(value)
    text = value.respond_to?(:to_plain_text) ? value.to_plain_text : strip_tags(value.to_s)
    text.squish.truncate(META_DESCRIPTION_LENGTH, separator: ' ')
  end
end

module MetaTagsHelper
  META_DESCRIPTION_LENGTH = 160

  # 레이아웃에서 display_meta_tags 직전에 호출.
  # 액션에서 정한 @title / @meta_description / @meta_image / @og_type 을 반영한다.
  def apply_default_meta_tags
    title       = @title.presence || t(:default_title)
    description = @meta_description
    keywords    = @meta_keywords
    # 데모 사이트는 예시 분양 내용이 아니라 '무료로 이런 페이지를 만들 수 있다'는 내용으로 검색·공유되게 한다
    if demo?
      home        = controller_name == 'home' && action_name == 'index'
      # 블로그·공지사항 글은 글마다 쓴 내용을 그대로 살린다
      unless %w[blogs notices].include?(controller_name) && action_name == 'show' && description.present?
        description = home ? t('demo.seo.description') : t('demo.seo.page_description', title: title)
      end
      title       = t('demo.seo.title') if home
      keywords    = t('demo.seo.keywords')
    end
    # 목록 2페이지부터는 제목이 1페이지와 겹치지 않게
    title       = t(:page_number, title: title, page: params[:page].to_i) if params[:page].to_i > 1
    description = meta_description_text(description)
    canonical   = canonical_url_for_current_page
    image       = absolute_url(@meta_image.presence || image_url('intro1.jpg'))

    set_meta_tags(
      site: seo_site_name,
      title: title,
      description: description,
      keywords: keywords,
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
        site_name: seo_site_name,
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

  # 검색·공유에 나오는 사이트 이름
  def seo_site_name
    demo? ? t('demo.seo.site_name') : t(:application_name)
  end

  # 공유 미리보기·구조화 데이터의 이미지는 https:// 부터 시작하는 주소여야 한다.
  # (운영은 asset_host 가 '//...' 이고, 개발은 업로드 주소가 '/uploads/...' 라서 그대로 쓰면 안 됨)
  def absolute_url(url)
    url = url.to_s
    return if url.blank?
    return url if url.match?(%r{\Ahttps?://}i)
    return "#{request.protocol}#{url.delete_prefix('//')}" if url.start_with?('//')

    "#{request.base_url}/#{url.delete_prefix('/')}"
  end

  # 본문(HTML / ActionText 포함)을 검색 결과용 한 줄 설명으로
  def meta_description_text(value)
    text = value.respond_to?(:to_plain_text) ? value.to_plain_text : strip_tags(value.to_s)
    text.squish.truncate(META_DESCRIPTION_LENGTH, separator: ' ')
  end
end

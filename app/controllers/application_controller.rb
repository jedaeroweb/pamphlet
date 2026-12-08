class ApplicationController < ActionController::Base
  layout :layout

  before_action :normalize_seo_query_params
  before_action :before_init
  # 메타 태그는 액션에서 정한 @title / @meta_description 등을 반영해야 하므로
  # before_action 이 아니라 레이아웃 렌더 시점(MetaTagsHelper#apply_default_meta_tags)에 설정
  helper_method :seo_noindex?, :canonical_url_for_current_page

  def before_init
    # 컨트롤러별 설명(meta_description_location 등)이 있으면 그것을, 없으면 기본 설명
    @meta_description = t("meta_description_#{controller_name.singularize}", default: t(:meta_description))
    @meta_keywords    = t(:meta_keywords)

    @aside_blog_categories = BlogCategory.where(:enable=>true)
    @tags = Blog.tag_counts_on(:tags, :limit => 20, :order => "taggings_count desc")
  end

  # 내부 링크에 locale 유지
  # 단, 기본 언어는 URL에 붙이지 않음
  def default_url_options(options = {})
    opts = options ? options.dup : {}

    locale = I18n.locale.to_s
    if locale != I18n.default_locale.to_s
      opts[:locale] ||= locale
    end

    opts
  end

  def layout
    if params[:no_layout]
      false
    else
      'application'
    end
  end


  protected

  # 기본 locale 제거 + page=1 제거
  # 예:
  # /products?locale=ko&page=2 -> /products?page=2
  # /products?page=1&locale=en -> /products?locale=en
  def normalize_seo_query_params
    clean = request.query_parameters.deep_dup
    changed = false

    # 기본 locale 제거
    #    if clean["locale"].to_s == I18n.default_locale.to_s
    #  clean.delete("locale")
    #  changed = true
    #end

    # page=1 제거
    if clean["page"].to_s == "1"
      clean.delete("page")
      changed = true
    end

    return unless changed

    uri = URI.parse(request.path)
    uri.query = clean.to_query.presence

    redirect_to uri.to_s, status: :moved_permanently
  end

  # 공통 noindex 규칙
  # 필요하면 각 컨트롤러에서 override 가능
  def seo_noindex?
    return true if params[:no_layout].present?
    # 관리용 작성/수정 화면 (문의하기 작성 화면은 공개 페이지라 제외)
    return true if action_name == 'edit'
    return true if action_name == 'new' && controller_name != 'contacts'
    return true if params[:sort].present?
    return true if params[:q].present?

    # 흔한 facet/filter/UI 파라미터들
    filter_keys = %w[
      color size brand price_min price_max
      tag tags search keyword order direction
      per view tab commit utf8
    ]

    (params.keys.map(&:to_s) & filter_keys).any?
  end

  # canonical에는 locale(비기본 언어만) + page(2 이상만)만 허용
  # 나머지 sort/filter/q 등은 제거
  def canonical_url_for_current_page
    allowed = {}

    page = params[:page].to_i
    allowed[:page] = page if page > 1

    locale = params[:locale].presence&.to_s
    if locale.present? && locale != I18n.default_locale.to_s
      allowed[:locale] = locale
    end

    uri = URI.parse(request.base_url + request.path)
    uri.query = allowed.to_query.presence
    uri.to_s
  end

  def current_ability
    @current_ability ||= UserAbility.new(current_user)
  end

  rescue_from CanCan::AccessDenied do |exception|
    redirect_to new_user_session_path, :notice => t(:login_first)
  end


  def verify_turnstile
    token = params["cf-turnstile-response"]
    return false if token.blank?

    uri = URI("https://challenges.cloudflare.com/turnstile/v0/siteverify")
    response = Net::HTTP.post_form(uri, {
      "secret" => ENV["TURNSTILE_SECRET_KEY"],
      "response" => token,
      "remoteip" => request.remote_ip
    })

    json = JSON.parse(response.body)
    json["success"] == true
  end
end


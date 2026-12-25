class ApplicationController < ActionController::Base
  include Authentication

  layout :layout

  before_action :normalize_seo_query_params
  before_action :before_init
  # 메타 태그는 액션에서 정한 @title / @meta_description 등을 반영해야 하므로
  # before_action 이 아니라 레이아웃 렌더 시점(MetaTagsHelper#apply_default_meta_tags)에 설정
  helper_method :seo_noindex?, :canonical_url_for_current_page, :admin_signed_in?, :current_admin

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
    elsif turbo_frame_request?
      # turbo-frame 요청(edit in place 등)은 프레임 부분만 필요하므로 가벼운 레이아웃 사용
      'turbo_rails/frame'
    else
      'application'
    end
  end


  # 관리자 = users 테이블에서 admin=true 인 회원.
  # 관리자 로그인 화면도 같은 회원 로그인을 쓰고, 관리자 여부는 이걸로만 구분한다.
  def admin_signed_in?
    user_signed_in? && current_user.admin?
  end

  def current_admin
    current_user if admin_signed_in?
  end

  def authenticate_admin!(_opts = {})
    return if admin_signed_in?
    redirect_to new_admin_session_path, alert: t(:admin_login_required)
  end

  protected

  # 다른 before_action 과 화면보다 먼저 언어를 정하고, 요청이 끝나면 되돌린다.
  # ?locale= 로 고른 언어는 세션에 기억한다 (선택창은 없음)
  private def process_action(*)
    session[:locale] = params[:locale] if site_locale?(params[:locale])
    I18n.with_locale(site_locale?(session[:locale]) ? session[:locale] : I18n.default_locale) { super }
  end

  def site_locale?(value)
    I18n.available_locales.map(&:to_s).include?(value.to_s)
  end

  # impressionist 는 세션 id 로 조회수를 세는데, 세션 쿠키가 없는 첫 방문(검색엔진에서 바로 상세로 들어온 경우 등)이면
  # 세션이 아직 로드되지 않아 id 가 nil 이라 500 이 난다. 조회수 기록 전에 세션을 만들어 둔다.
  def ensure_session_for_impressionist
    session[:visited] ||= true
  end

  # 관리자 화면에서 '숨김'으로 바꾼 글은 주소를 직접 입력해도 관리자 말고는 볼 수 없다
  def ensure_visible!(record)
    raise ActiveRecord::RecordNotFound unless record.enable? || admin_signed_in?
  end

  # 여러 사람이 함께 쓰는 데모 계정은 수정하거나 탈퇴할 수 없다
  def protect_demo_account(user = current_user)
    return unless user.demo?
    redirect_to({ action: :edit }, alert: t(:demo_account_protected), status: :see_other)
  end

  def require_admin_user!
    return if admin_signed_in?
    redirect_to new_user_session_path, alert: t(:login_first)
  end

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
    # 문의 접수 완료 화면
    return true if action_name == 'show' && controller_name == 'contacts'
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

  # canonical에는 locale(비기본 언어만) + page(2 이상만) + 컨트롤러가 정한 @canonical_params(카테고리)만 허용
  # locale 은 주소의 ?locale= 값이 아니라 실제로 표시되는 언어 기준
  # 나머지 sort/filter/q 등은 제거
  def canonical_url_for_current_page
    allowed = (@canonical_params || {}).dup

    page = params[:page].to_i
    allowed[:page] = page if page > 1

    allowed[:locale] = I18n.locale.to_s if I18n.locale != I18n.default_locale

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


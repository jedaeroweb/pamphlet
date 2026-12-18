class HomeController < ApplicationController
  def index
    @title = t(:meta_title_home)
    condition = { enable: true }

    @notices = Notice.where(condition).order('id desc').page(params[:page]).per(5)
    @galleries = Gallery.where(condition).order('id desc').page(params[:page]).per(6)
    @blog_count = Blog.where(condition).count
    @blogs = Blog.where(condition).page(0).per(6).order('id desc')
  end

  def demo
    noindex_fragment
    render layout: false  # 레이아웃 없이 내용만 렌더링
  end

  # 푸터 링크로 열면 일반 화면, 문의 폼의 '자세히 보기'(?popup=true)로 열면 모달 조각
  def privacy
    if params[:popup].present?
      noindex_fragment
      render partial: 'privacy_modal'
    else
      @controller_name = @title = '개인정보처리방침'
      @meta_description = "#{t(:application_name)} 개인정보처리방침 - 수집 항목, 이용 목적, 보유 기간 안내"
    end
  end

  def feed
    @blogs = Blog.where(enable: true).includes(:user, :blog_picture).with_rich_text_content.order(id: :desc).limit(20)
    respond_to do |format|
      format.rss { render :layout => false }
    end
  end

  def popup
    @meta_description=t(:meta_description_popup)  
  end

  private

  # 모달용 조각 화면은 검색 결과에 노출하지 않음 (레이아웃이 없어 메타 태그 대신 헤더로)
  def noindex_fragment
    response.set_header('X-Robots-Tag', 'noindex')
  end
end

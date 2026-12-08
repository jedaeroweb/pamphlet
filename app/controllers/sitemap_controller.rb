class SitemapController < ApplicationController
  # 검색엔진용 XML 사이트맵 (/sitemap.xml)
  def index
    @blogs     = Blog.where(enable: true).order(id: :desc).select(:id, :updated_at)
    @notices   = Notice.where(enable: true).order(id: :desc).select(:id, :updated_at)
    @galleries = Gallery.where(enable: true).order(id: :desc).select(:id, :updated_at)

    respond_to do |format|
      format.xml { render layout: false }
    end
  end
end

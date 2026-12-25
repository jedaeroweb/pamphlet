class BlogsController < ApplicationController
  before_action :set_page_name
  impressionist :actions => [:show]
  prepend_before_action :ensure_session_for_impressionist, only: [:show]
  before_action :require_admin_user!, except: [:index, :show]
  before_action :set_blog, only: [:show, :edit, :update, :destroy ]
  before_action -> { ensure_visible!(@blog) }, only: [:show]

  # GET /blogs
  # GET /blogs.json
  def index
    if params[:search_detail].present?
      session[:search_detail]=1
    else
      if params[:search_summary].present?
        session.delete(:search_detail)
      end
    end

    if params[:list_type].present?
      if params[:list_type]=='list'
        session[:blog_list_type]='list'
      else
        session[:blog_list_type]='module'
      end
    end

    @blog_category_count=BlogCategory.where(enable: true).count
    @blog_categories=BlogCategory.where(enable: true)

    params[:per_page] = 12 unless params[:per_page].present?

    # 카테고리 필터 (aside 링크는 blog_category_id, 예전 링크는 category)
    blog_category_id = params[:blog_category_id].presence || params[:category].presence
    if blog_category_id
      @blog_category = BlogCategory.find_by(id: blog_category_id, enable: true)
    end

    condition = { enable: true }

    if @blog_category.present?
      condition[:blog_category_id] = @blog_category.id
      @title = "#{@blog_category.title} - #{@controller_name}"
      @canonical_params = { blog_category_id: @blog_category.id }
    end

    @blog_count = Blog.where(condition).count
    @blogs = Blog.where(condition).page(params[:page]).per(params[:per_page]).order('id desc')

    respond_to do |format|
      format.html # _slide.html.erb
      format.json { render json: @blogs }
    end
  end

  # GET /blogs/1
  # GET /blogs/1.json
  def show
    @meta_keywords=@blog.tag_list+t(:meta_keywords)

    @title=@blog.title
    @meta_description = @blog.description.presence || @blog.content
    @og_type = 'article'
    @meta_image = @blog.blog_picture&.picture&.large_thumb&.url
    @prev_blog = Blog.where(enable: true).where('id < ?', @blog.id).order(id: :desc).first
    @next_blog = Blog.where(enable: true).where('id > ?', @blog.id).order(id: :asc).first

    respond_to do |format|
      format.html # show.html.erb
      format.json { render :json => @blog }
    end
  end

  # GET /companies/complete
  def new
    @blog = Blog.new
    @blog.build_blog_picture
  end

  # GET /companies/1/edit
  def edit
    @blog.build_blog_picture unless @blog.blog_picture
  end

  # POST /companies
  # POST /companies.json
  def create
    @blog = Blog.new(blog_params)

    respond_to do |format|
      if @blog.save
        format.html { redirect_to @blog, notice: t(:blog, scope: [:activerecord, :models])+t(:message_success_create) }
        format.json { render :show, status: :created, location: @blog }
      else
        @blog.build_blog_picture unless @blog.blog_picture

        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @blog.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /companies/1
  # PATCH/PUT /companies/1.json
  def update
    respond_to do |format|
      if @blog.update(blog_params.except(:user_id))
        format.html { redirect_to @blog, notice: t(:blog, scope: [:activerecord, :models])+t(:message_success_update) }
        format.json { render :show, status: :ok, location: @blog }
      else
        @blog.build_blog_picture unless @blog.blog_picture

        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @blog.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /companies/1
  # DELETE /companies/1.json
  def destroy
    @blog.destroy
    respond_to do |format|
      format.html { redirect_to blogs_url, notice: t(:blog, scope: [:activerecord, :models])+t(:message_success_delete) }
      format.json { head :no_content }
    end
  end

  private

  def set_page_name
    @application_name=t(:application_name)
    @controller_name= t(:blog, scope: [:activerecord, :models])
    @title=@controller_name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_blog
    @blog = Blog.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def blog_params
    permitted = params.require(:blog).permit(:blog_category_id, :title, :description, :content, blog_picture_attributes: [:id, :picture])
    # 사진을 새로 고르지 않았으면 빈 사진 레코드를 만들지 않음
    permitted.delete(:blog_picture_attributes) if permitted.dig(:blog_picture_attributes, :picture).blank?
    permitted.merge(user_id: current_admin.id)
  end
end

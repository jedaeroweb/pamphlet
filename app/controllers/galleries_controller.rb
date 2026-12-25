class GalleriesController < ApplicationController
  before_action :set_page_name
  before_action :require_admin_user!, except: [:index, :show]
  before_action :set_gallery, only: [:show, :edit, :update, :destroy]
  before_action -> { ensure_visible!(@gallery) }, only: [:show]

  # GET /galleries
  # GET /galleries.json
  def index
    @gallery_categories = GalleryCategory.all
    unless @gallery_categories.count.zero?
    if (params[:gallery_category_id])
      @gallery_category_id = params[:gallery_category_id].to_i
    else
      @gallery_category_id = @gallery_categories[0].id
    end
    end

    # 첫 카테고리는 /galleries 와 내용이 같으므로 canonical 을 따로 두지 않음
    gallery_category = @gallery_categories.find { |category| category.id == @gallery_category_id }
    if gallery_category && gallery_category != @gallery_categories.first
      @title = "#{gallery_category.title} - #{@controller_name}"
      @canonical_params = { gallery_category_id: gallery_category.id }
    end

    @galleries = Gallery.where(:gallery_category_id => @gallery_category_id, :enable => true).order(:id => 'desc').page(params[:page]).per(30)

    unless @galleries.count.zero?
    if (params[:id])
      @gallery = Gallery.where(:enable => true).find(params[:id])
    else
      @gallery = @galleries[0]
    end
    end

    respond_to do |format|
      format.html # index.html.erb
      format.json { render :json => @galleries }
    end
  end

  # GET /galleries/1
  # GET /galleries/1.json
  def show
    @gallery_categories = GalleryCategory.all
    @gallery_category_id = @gallery.gallery_category_id
    @galleries = Gallery.where(:gallery_category_id => @gallery_category_id, :enable => true).order(:id => 'desc').page(params[:page]).per(30)

    @title = @gallery.title
    @meta_description = @gallery.content
    @meta_image = @gallery.photo.url
  end

  # GET /galleries/new
  # GET /galleries/new.json
  def new
    @gallery = Gallery.new
    @gallery_categories = GalleryCategory.all
    if (params[:gallery_category_id])
      @gallery_category_id = params[:gallery_category_id].to_i
    end

    respond_to do |format|
      format.html # new.html.erb
      format.json { render :json => @gallery }
    end
  end

  # GET /galleries/1/edit
  def edit
    @gallery_categories = GalleryCategory.all
    @gallery_category_id = @gallery.gallery_category_id
  end

  # POST /galleries
  # POST /galleries.json
  def create
    @gallery = Gallery.new(gallery_params)

    respond_to do |format|
      if @gallery.save
        format.html { redirect_to gallery_url(@gallery), :notice => @controller_name + t(:message_success_create) }
        format.json { render :json => @gallery, :status => :created, :location => @gallery }
      else
        @gallery_categories = GalleryCategory.all
        @gallery_category_id = @gallery.gallery_category_id
        format.html { render :action => "new", status: :unprocessable_content }
        format.json { render :json => @gallery.errors, :status => :unprocessable_entity }
      end
    end
  end

  # PUT /galleries/1
  # PUT /galleries/1.json
  def update
    respond_to do |format|
      if @gallery.update(gallery_params)
        format.html { redirect_to gallery_url(@gallery), :notice => @controller_name + t(:message_success_update) }
        format.json { head :ok }
      else
        @gallery_categories = GalleryCategory.all
        @gallery_category_id = @gallery.gallery_category_id
        format.html { render :action => "edit", status: :unprocessable_content }
        format.json { render :json => @gallery.errors, :status => :unprocessable_entity }
      end
    end
  end

  # DELETE /galleries/1
  # DELETE /galleries/1.json
  def destroy
    @gallery.destroy

    respond_to do |format|
      format.html { redirect_to galleries_url(:gallery_category_id => @gallery.gallery_category_id), :notice => @controller_name + t(:message_success_delete) }
      format.json { head :ok }
    end
  end

  private

  def set_page_name
    @application_name=t(:application_name)
    @controller_name= t(:gallery, scope: [:activerecord, :models])
    @title=@controller_name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_gallery
    @gallery = Gallery.find(params[:id])
  end

  # Never trust parameters from the scary internet, only allow the white list through.
  def gallery_params
    params.require(:gallery).permit(:gallery_category_id, :title, :photo, :photo_cache, :content, :location)
  end
end

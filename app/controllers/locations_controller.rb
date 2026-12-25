class LocationsController < ApplicationController
  before_action :set_page_name

  # GET /intro
  # GET /intro.json  
  def index
    
    respond_to do |format|
      format.html # index.html.erb
      format.json { render :json => @user }
    end
  end

  private

  def set_page_name
    @controller_name = t(:location, scope: [:activerecord, :models])
    @title = @controller_name
  end
end

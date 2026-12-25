class IntroController < ApplicationController
  before_action :set_page_name
  before_action :authenticate_user!, :except => [:index,:show]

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
    @application_name=t(:application_name)
    @controller_name= t(:intro, scope: [:activerecord, :models])
    @title=@controller_name
  end
end

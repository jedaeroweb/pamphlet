class Admin::HomeController < Admin::AdminController
  def index
    @dashboard = Dashboard.new
  end
end

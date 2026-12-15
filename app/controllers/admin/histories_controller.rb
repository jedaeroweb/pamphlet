class Admin::HistoriesController < Admin::AdminController
  include AdminEnableToggle
  before_action -> { @controller_name = t(:history, scope: [:activerecord, :models]) }
  before_action :set_history, only: [:show, :edit, :update, :destroy, :toggle_enable]

  # GET /histories
  # GET /histories.json
  def index
    params[:per_page] = 10 unless params[:per_page].present?

    @history_count = History.count
    @histories = History.page(params[:page]).per(params[:per_page]).order('id desc')

    respond_to do |format|
      format.html # index.html.erb
      format.json { render :json => @histories }
    end
  end

  # GET /histories/1
  # GET /histories/1.json
  def show
  end

  # GET /histories/new
  # GET /histories/new.json
  def new
    @history = History.new

    respond_to do |format|
      format.html # new.html.erb
      format.json { render :json => @history }
    end
  end

  # GET /histories/1/edit
  def edit
  end

  # POST /histories
  # POST /histories.json
  def create
    @history = History.new(history_params)

    respond_to do |format|
      if @history.save
        format.html { redirect_to admin_history_url(@history), :notice => @controller_name + t(:message_success_create) }
        format.json { render :json => @history, :status => :created, :location => @history }
      else
        format.html { render :action => "new", :status => :unprocessable_content }
        format.json { render :json => @history.errors, :status => :unprocessable_entity }
      end
    end
  end

  # PUT /histories/1
  # PUT /histories/1.json
  def update
    respond_to do |format|
      if @history.update(history_params)
        format.html { redirect_to admin_history_url(@history), :notice => @controller_name + t(:message_success_update) }
        format.json { head :ok }
      else
        format.html { render :action => "edit", :status => :unprocessable_content }
        format.json { render :json => @history.errors, :status => :unprocessable_entity }
      end
    end
  end

  # DELETE /histories/1
  # DELETE /histories/1.json
  def destroy
    @history.destroy

    respond_to do |format|
      format.html { redirect_to admin_histories_url }
      format.json { head :ok }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_history
    @history = History.find(params[:id])
  end

  # Never trust parameters from the scary internet, only allow the white list through.
  def history_params
    params.require(:history).permit(:year, :month, :title, :content, :enable).merge(user_id: current_user.id)
  end
end

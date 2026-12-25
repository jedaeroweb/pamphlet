class HistoriesController < ApplicationController
  before_action :set_page_name
  before_action :require_admin_user!, except: [:index, :show]
  before_action :set_history, only: [:show, :edit, :update, :destroy]
  before_action -> { ensure_visible!(@history) }, only: [:show]

  # GET /histories
  # GET /histories.json
  def index
    @histories = History.where(enable: true).order('year desc,month desc').page(params[:page]).per(20)
    # 방금 추가된 연혁은 강조 표시 (create 후 목록 새로고침 시)
    @highlight_history_id = flash[:history_created_id]
    
    respond_to do |format|
      format.html # index.html.erb
      format.json { render json: @histories }
    end
  end

  # GET /histories/1
  # GET /histories/1.json
  def show
    @title = @history.title
    @meta_description = @history.content.presence || @meta_description

    respond_to do |format|
      format.html # show.html.erb
      format.json { render json: @history }
    end
  end

  # GET /histories/new
  # GET /histories/new.json
  def new
    @history = History.new(year: Date.current.year)
    
    respond_to do |format|
      format.html # new.html.erb
      format.json { render json: @history }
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
        # 연도/월에 따라 들어갈 자리가 다르므로 목록 전체를 새로 그리고, 새 항목을 강조
        format.turbo_stream do
          flash[:history_created_id] = @history.id
          render turbo_stream: turbo_stream.refresh(request_id: nil)
        end
        format.html { redirect_to histories_path, :notice=> @controller_name +t(:message_success_create)}
        format.json { render json: @history, status: :created, location: @history }
      else
        format.html { render action: "new", status: :unprocessable_content }
        format.json { render json: @history.errors, status: :unprocessable_entity }
      end
    end
  end

  # PUT /histories/1
  # PUT /histories/1.json
  def update
    respond_to do |format|
      if @history.update(history_params)
        if @history.saved_change_to_year?
          # 연도가 바뀌면 타임라인의 다른 연도 묶음으로 옮겨가야 하므로 목록 전체를 새로 그림
          format.turbo_stream { render turbo_stream: turbo_stream.refresh(request_id: nil) }
        else
          format.turbo_stream { render turbo_stream: turbo_stream.replace(@history, partial: 'histories/history', locals: { history: @history, updated: true }) }
        end
        format.html { redirect_to histories_path, :notice=> @controller_name +t(:message_success_update)}
        format.json { head :no_content }
      else
        format.html { render action: "edit", status: :unprocessable_content }
        format.json { render json: @history.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /histories/1
  # DELETE /histories/1.json
  def destroy
    @history.destroy

    respond_to do |format|
      if History.where(year: @history.year, enable: true).exists?
        format.turbo_stream { render turbo_stream: turbo_stream.remove(@history) }
      else
        # 해당 연도의 마지막 항목이면 연도 묶음까지 없어져야 하므로 새로 그림
        format.turbo_stream { render turbo_stream: turbo_stream.refresh(request_id: nil) }
      end
      format.html { redirect_to histories_path }
      format.json { head :no_content }
    end
  end
  
  private

  def set_page_name
    @application_name=t(:application_name)
    @controller_name= t(:history, scope: [:activerecord, :models])
    @title=@controller_name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_history
    @history = History.find(params[:id])
  end
  
  # Never trust parameters from the scary internet, only allow the white list through.
  def history_params
    params.require(:history).permit(:year, :month, :title, :content).merge(user_id: current_admin.id)
  end  
end

class Admin::UsersController < Admin::AdminController
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  # 체험용 회원 계정이 바뀌거나 지워지면 데모 로그인이 안 된다
  before_action -> { protect_demo_account(@user) }, only: [:update, :destroy]

  # GET /Users
  # GET /Users.json
  def index
    params[:per_page] = 10 unless params[:per_page].present?

    condition = {enable: true, admin: false}

    like = false

    if params[:search_field].present? and params[:search_word].present?
      case params[:search_field]
      when 'name'
        condition_sql = 'name like ?'
        like = true
      when 'phone'
        condition_sql = 'phone like ?'
        like = true
      when 'unique_number'
        condition_sql = 'user_unique_numbers.unique_number like ?'
        like = true
      end
    end

    if like
      @user_count = User.where(condition).where(condition_sql, '%' + params[:search_word].strip + '%').count
      @users = User.where(condition).where(condition_sql, '%' + params[:search_word].strip + '%').page(params[:page]).per(params[:per_page]).order('id desc')
    else
      @user_count = User.where(condition).count
      @users = User.where(condition).page(params[:page]).per(params[:per_page]).order('id desc')
    end

    respond_to do |format|
      format.html
      format.json { render json: @users.as_json(only: [:id, :nickname, :email]) }
    end
  end

  # GET /Users/1
  # GET /Users/1.json
  def show
    @contacts = @user.contacts.includes(:contact_category).with_rich_text_content.order(id: :desc)
  end

  # GET /Users/complete
  def new
    @user = User.new
  end

  # GET /Users/1/edit
  def edit
  end

  # POST /Users
  # POST /Users.json
  def create
    @user = User.new(user_params)
    @user.email = User.dummy_email if @user.email.blank?
    # 관리자가 대신 등록하는 고객이라 비밀번호는 임의로 넣는다 (고객은 비밀번호 찾기로 새로 정할 수 있다)
    @user.password = SecureRandom.base64(12)

    respond_to do |format|
      if @user.save
        format.html { redirect_to admin_user_path(@user), notice: t(:user, scope: [:activerecord, :models])+t(:message_success_create) }
        format.json { render :show, status: :created, location: @user }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /Users/1
  # PATCH/PUT /Users/1.json
  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to admin_user_path(@user), notice: t(:user, scope: [:activerecord, :models])+t(:message_success_update) }
        format.json { render :show, status: :ok, location: @user }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /Users/1
  # DELETE /Users/1.json
  def destroy
    @user.destroy
    respond_to do |format|
      format.html { redirect_to admin_users_url, notice: t(:user, scope: [:activerecord, :models])+t(:message_success_delete) }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_user
    # 관리자 계정은 여기서 다루지 않는다 (본인 정보는 /admins/edit)
    @user = User.where(admin: false).find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def user_params
    permitted = params.require(:user).permit(:nickname, :phone, :email)
    # 이메일 없는 고객을 그대로 비워 두고 저장하면 자동 주소를 유지한다
    permitted.delete(:email) if permitted[:email].blank? && @user&.dummy_email?
    permitted
  end
end

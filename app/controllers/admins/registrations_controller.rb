class Admins::RegistrationsController < Devise::RegistrationsController
  # 관리자도 user 스코프로 로그인하므로 Devise 의 admin 스코프 확인 대신 authenticate_admin! 으로 막는다
  skip_before_action :authenticate_scope!, only: [:edit, :update]
  before_action :authenticate_admin!
  before_action :set_user, only: [:edit, :update]
  layout -> { %w[edit update].include?(action_name) ? 'admin/application' : 'admin/login' }

  # GET /admins
  # GET /admins.json
  def index
  end

  def new
  end

  # GET /admins/edit
  def edit
  end

  # PATCH/PUT /admins
  def update
    if @user.update_with_password(user_params)
      # 비밀번호를 바꿔도 로그인이 풀리지 않게 한다
      bypass_sign_in(@user, scope: :user)
      redirect_to edit_admin_registration_path, notice: '관리자 정보가 수정되었습니다.', status: :see_other
    else
      @user.clean_up_passwords
      set_minimum_password_length
      render :edit, status: :unprocessable_content
    end
  end

  # POST /users
  # POST /users.json
  def create
  end

  private

  # 저장에 실패했을 때 헤더의 이름까지 입력값으로 바뀌지 않도록 current_user 와 따로 불러온다
  def set_user
    @user = User.find(current_user.id)
  end

  def user_params
    params.require(:user).permit(:email, :nickname, :phone, :description, :password, :password_confirmation, :current_password,
                                 user_picture_attributes: [:id, :picture, :_destroy])
  end
end

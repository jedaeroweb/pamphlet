class Users::RegistrationsController < ApplicationController
  layout :layout
  before_action :set_page_name
  before_action :require_no_authentication, only: [:new, :create]
  before_action :authenticate_user!, only: [:edit, :update, :destroy]
  before_action :protect_demo_account, only: [:update, :destroy]
  before_action :set_user, only: [:edit, :update]

  # GET /users/new
  def new
    @user = User.new
  end

  # POST /users
  def create
    @user = User.new(sign_up_params)

    if Rails.env.production? && !verify_turnstile
      @user.errors.add(:base, t(:robot_blocked))
      render :new
    elsif @user.save
      # 로그인이 필요한 화면에서 넘어와 가입했으면 그 화면으로 돌려보낸다
      return_to = session[:return_to]
      start_new_session_for(@user)
      redirect_to return_to || root_path, notice: t('authentication.signed_up')
    else
      render :new
    end
  end

  # GET /users/edit
  def edit
  end

  # PUT /users
  def update
    if @user.update_with_password(account_update_params)
      # 수정 후에는 수정 화면으로 돌아와서 완료 메시지를 보여준다
      redirect_to edit_user_registration_path, notice: t('authentication.account_updated')
    else
      render :edit
    end
  end

  # DELETE /users
  def destroy
    current_user.destroy
    terminate_session
    redirect_to root_path, notice: t('authentication.account_destroyed'), status: :see_other
  end

  def layout
    if(params[:no_layout])
      return nil
    else
      return 'application'
    end
  end

  private

  def set_page_name
    @controller_name=t('activerecord.models.user')
  end

  # 저장에 실패했을 때 헤더의 이름까지 입력값으로 바뀌지 않도록 current_user 와 따로 불러온다
  def set_user
    @controller_name = t('user_form.edit_title')
    @user = User.find(current_user.id)
  end

  def account_update_params
    params.require(:user).permit(:email, :nickname, :phone, :description, :password, :password_confirmation, :current_password,
                                 user_picture_attributes: [:id, :picture, :_destroy])
  end

  def sign_up_params
    params.require(:user).permit(:email, :nickname, :phone, :password, :password_confirmation,
                                 user_picture_attributes: [:picture])
  end
end

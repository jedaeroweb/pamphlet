class Admins::RegistrationsController < ApplicationController
  before_action :authenticate_admin!
  before_action :protect_demo_account, only: :update
  before_action :set_user
  layout 'admin/application'

  # GET /admins/edit
  def edit
  end

  # PATCH/PUT /admins
  def update
    if @user.update_with_password(user_params)
      redirect_to edit_admin_registration_path, notice: t(:admin_profile_updated), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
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

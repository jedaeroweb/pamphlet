class Users::RegistrationsController < Devise::RegistrationsController
  layout :layout
    
  def initialize(*params)
    super(*params)
    @controller_name=t('activerecord.models.user')
  end
  
  def index
    @users = User.order('id desc').page(params[:page]).per(10)
    
    respond_to do |format|
      format.html # index.html.erb
      format.json { render :json => @notices }
    end
  end
  
  def show
    @users = User.order('id desc').page(params[:page]).per(10)
    
    respond_to do |format|
      format.html # index.html.erb
      format.json { render :json => @notices }
    end
  end
    
 # GET /resource/sign_up
#  def new
#    resource = build_resource({})
#    respond_with resource
#  end

  # POST /resource
  def create
    build_resource(resource_params)
    
    if Rails.env.production? && !verify_turnstile
      resource.errors.add(:base, '로봇 차단됨')
      result=false
    else
      result=resource.save
    end
    
    if result
      if resource.active_for_authentication?
        set_flash_message :notice, :signed_up if is_navigational_format?
        sign_in(resource_name, resource)
        respond_with resource, :location => after_sign_up_path_for(resource)
      else
        set_flash_message :notice, :"signed_up_but_#{resource.inactive_message}" if is_navigational_format?
        expire_session_data_after_sign_in!
        respond_with resource, :location => after_inactive_sign_up_path_for(resource)
      end
    else
      clean_up_passwords resource
      set_minimum_password_length
      respond_with resource
    end
  end
  
   def after_sign_up_path_for(resource)
    after_sign_in_path_for(resource)
  end

  # The path used after sign up for inactive accounts. You need to overwrite
  # this method in your own RegistrationsController.
  def after_inactive_sign_up_path_for(resource)
    respond_to?(:root_path) ? root_path : "/"
  end

  # GET /users/edit
  def edit
    @controller_name = '회원정보 수정'
    super
  end

  # PUT /users
  def update
    @controller_name = '회원정보 수정'
    super
  end

  # 수정 후에는 수정 화면으로 돌아와서 완료 메시지를 보여준다
  def after_update_path_for(resource)
    edit_user_registration_path
  end
  
  def layout
    if(params[:no_layout])
      return nil
    else
      return 'application'
    end
  end
  
  protected
  
  def account_update_params
    params.require(:user).permit(:email, :nickname, :phone, :description, :password, :password_confirmation, :current_password,
                                 user_picture_attributes: [:id, :picture, :_destroy])
  end  
  
  private

  def resource_params
    params.require(:user).permit(:email, :nickname, :phone, :password, :password_confirmation,
                                 user_picture_attributes: [:picture])
  end
end
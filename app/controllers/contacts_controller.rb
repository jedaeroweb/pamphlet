class ContactsController < ApplicationController
  before_action :set_page_name
  before_action :authenticate_user!, :except => [:new,:complete,:create, :show]
  before_action :set_contact, only: [:show, :edit, :update, :destroy]

  
  def complete
  end  

  # GET /contact/1 (문의 접수 완료 화면)
  def show
    # 화면 자체가 접수 완료 안내이므로 같은 내용의 알림은 겹쳐 띄우지 않음
    flash.delete(:notice)
  end

  # GET /contact/new
  def new
    @contact = Contact.new
    if params[:contact_category_id]
      @contact_category_id=params[:contact_category_id]
    end
  end

  # POST /contact
  # POST /contact.json
  def create
    @contact = Contact.new(contact_params)
    @contact_category_id = @contact.contact_category_id

    if Rails.env.production? && !verify_turnstile
      @contact.errors.add(:base, t('contact_form.robot_failed'))
      return render :new, status: :unprocessable_content
    end

    # 로그인한 경우: 폼의 name/email은 무시하고 현재 사용자에 연결
    user = user_signed_in? ? current_user : guest_user
    @contact.user = user
    @contact.content = @contact.raw_content

    unless @contact.valid?(user_signed_in? ? nil : :guest)
      return render :new, status: :unprocessable_content
    end

    # 문의 저장에 실패하면 새로 만든 사용자도 함께 취소
    ActiveRecord::Base.transaction do
      user.save! unless user_signed_in?
      @contact.save!
    end
    redirect_to @contact, notice: t('contact_form.created')
  rescue ActiveRecord::RecordInvalid => e
    @contact.errors.add(:base, e.record.errors.full_messages.to_sentence)
    render :new, status: :unprocessable_content
  end

  # PATCH/PUT /contact/1
  # PATCH/PUT /contact/1.json
  def update
    respond_to do |format|
      if @contact.update(notice_params)
        format.html { redirect_to @contact, notice: @controller_name +t(:message_success_update)}
        format.json { head :no_content }
      else
        format.html { render action: 'edit' }
        format.json { render json: @contact.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /contact/1
  # DELETE /contact/1.json
  def destroy
    @contact.destroy
    
    respond_to do |format|
      format.html { redirect_to contacts_url }
      format.json { head :no_content }
    end
  end

  private

  def set_page_name
    @application_name=t(:application_name)
    @controller_name= t(:contact, scope: [:activerecord, :models])
    @title=@controller_name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_contact
    @contact = Contact.find(params[:id])
  end
  
  # 이메일 기준으로 기존 사용자를 찾거나 새 사용자를 준비 (저장은 하지 않음)
  def guest_user
    email = @contact.email.to_s.strip.downcase.presence || User.dummy_email
    user = User.find_or_initialize_by(email: email)
    user.nickname = @contact.name.to_s.strip if user.nickname.blank?

    if user.new_record?
      user.phone    = @contact.phone.to_s.strip
      user.password = SecureRandom.base64(12)
    end
    user
  end

  # Never trust parameters from the scary internet, only allow the white list through.
  def contact_params
    params.require(:contact).permit(:id, :name, :phone, :email,:contact_category_id,:raw_content)
  end
end
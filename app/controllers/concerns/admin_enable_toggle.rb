# 관리자 목록의 "보임" 스위치: PATCH /admin/<resources>/:id/toggle_enable {enable: true|false}
module AdminEnableToggle
  extend ActiveSupport::Concern

  def toggle_enable
    record = instance_variable_get("@#{controller_name.singularize}")
    if record.update(enable: ActiveModel::Type::Boolean.new.cast(params[:enable]))
      render json: { id: record.id, enable: record.enable }
    else
      render json: { errors: record.errors.full_messages }, status: :unprocessable_entity
    end
  end
end

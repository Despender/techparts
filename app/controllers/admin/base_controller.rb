# [ВЛАСНИЙ КОД] Базовий контролер адмін-панелі: доступ лише для менеджера й адміністратора (FR-2.5)
module Admin
  class BaseController < ApplicationController
    layout "admin"
    before_action :require_login
    before_action :require_staff

    private

    def require_admin
      return if current_user.admin?

      redirect_to admin_root_path, alert: "Ця сторінка доступна лише адміністратору."
    end
  end
end

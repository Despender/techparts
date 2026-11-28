# [ВЛАСНИЙ КОД] Керування користувачами і ролями — лише адміністратор
module Admin
  class UsersController < BaseController
    before_action :require_admin

    def index
      @users = User.order(:id)
    end

    def update
      user = User.find(params[:id])
      if user == current_user
        redirect_to admin_users_path, alert: "Не можна змінити власну роль.", status: :see_other
      elsif User.roles.key?(params.dig(:user, :role))
        user.update_columns(role: User.roles[params[:user][:role]])
        redirect_to admin_users_path, notice: "Роль користувача змінено.", status: :see_other
      else
        redirect_to admin_users_path, alert: "Невідома роль.", status: :see_other
      end
    end
  end
end

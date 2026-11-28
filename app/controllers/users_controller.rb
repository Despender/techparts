# [ВЛАСНИЙ КОД] Реєстрація покупця (UC-01, FR-1.1–1.4)
class UsersController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params) # роль за замовчуванням — customer (FR-1.4)

    if @user.save
      log_in(@user)
      redirect_to root_path, notice: "Реєстрація успішна. Ласкаво просимо до TechParts!", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :phone, :password, :password_confirmation)
  end
end

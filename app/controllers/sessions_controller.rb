# [ВЛАСНИЙ КОД] Вхід / вихід (UC-02, FR-2.1, FR-2.4)
class SessionsController < ApplicationController
  def new
    redirect_to root_path if logged_in?
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)

    if user&.locked?
      flash.now[:alert] = "Забагато невдалих спроб. Спробуйте знову за 15 хвилин."
      render :new, status: :unprocessable_entity
    elsif user&.authenticate(params[:password].to_s)
      user.reset_failed_attempts!
      log_in(user)
      redirect_to after_login_path(user), notice: "Ви увійшли як #{user.name}.", status: :see_other
    else
      user&.register_failed_attempt!
      flash.now[:alert] = "Невірний e-mail або пароль."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Ви вийшли з системи.", status: :see_other
  end

  private

  def after_login_path(user)
    return_to = session.delete(:return_to)
    return admin_root_path if user.staff?

    return_to.presence || root_path
  end
end

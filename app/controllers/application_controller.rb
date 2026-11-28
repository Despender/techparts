# [ГЕНЕРОВАНО] базовий клас контролерів (rails new); [ВЛАСНЕ] — сесії, поточний користувач, кошик, перевірка ролей
class ApplicationController < ActionController::Base
  helper_method :current_user, :logged_in?, :current_cart, :cart_items_count, :root_categories

  private

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    return if logged_in?

    session[:return_to] = request.fullpath if request.get?
    redirect_to login_path, alert: "Увійдіть у систему, щоб продовжити."
  end

  def require_staff
    return if current_user&.staff?

    redirect_to root_path, alert: "Недостатньо прав для перегляду цієї сторінки."
  end

  # Вхід: нова сесія (захист від session fixation) + об'єднання гостьового кошика з кошиком покупця
  def log_in(user)
    guest_cart = Cart.find_by(id: session[:cart_id], user_id: nil)
    return_to = session[:return_to]
    reset_session
    session[:user_id] = user.id
    session[:return_to] = return_to if return_to
    @current_user = user
    @current_cart = nil
    (user.cart || user.create_cart!).merge!(guest_cart) if guest_cart
  end

  # Кошик, який уже існує (не створює записів у БД) — для лічильника в шапці
  def existing_cart
    if logged_in?
      current_user.cart
    else
      Cart.find_by(id: session[:cart_id], user_id: nil)
    end
  end

  # Кошик поточного відвідувача (створюється за потреби): гість — за id у сесії, покупець — у БД
  def current_cart
    @current_cart ||= if logged_in?
                        current_user.cart || current_user.create_cart!
                      else
                        guest = Cart.find_by(id: session[:cart_id], user_id: nil)
                        guest || Cart.create!.tap { |cart| session[:cart_id] = cart.id }
                      end
  end

  def cart_items_count
    cart = existing_cart
    cart ? cart.items_count : 0
  end

  def root_categories
    @root_categories ||= Category.roots.ordered.includes(:children)
  end
end

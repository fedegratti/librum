class ApplicationController < ActionController::API
  include Authentication
  include Pundit::Authorization

  rescue_from Pundit::NotAuthorizedError, with: :forbidden

  private

  def current_user
    Current.user
  end

  def forbidden
    render json: { error: "Forbidden" }, status: :forbidden
  end
end

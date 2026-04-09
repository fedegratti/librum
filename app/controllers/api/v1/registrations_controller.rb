class Api::V1::RegistrationsController < ApplicationController
  allow_unauthenticated_access only: :create

  def create
    @user = User.new(registration_params)

    if @user.save
      start_new_session_for @user
      render :create, status: :created
    else
      render json: @user.errors, status: :unprocessable_content
    end
  end

  private

  def registration_params
    params.expect(registration: [ :name, :email_address, :password, :password_confirmation ])
  end
end

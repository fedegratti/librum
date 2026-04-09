class Api::V1::BorrowingsController < ApplicationController
  before_action :set_borrowing, only: :return

  def index
    @borrowings = policy_scope(Borrowing).active.includes(:book)
  end

  def create
    @borrowing = Borrowing.new(borrowing_params)
    @borrowing.user = current_user
    @borrowing.borrowed_at = Time.current
    authorize @borrowing

    if @borrowing.save
      render :create, status: :created
    else
      render json: @borrowing.errors, status: :unprocessable_content
    end
  end

  def return
    authorize @borrowing
    @borrowing.update!(returned_at: Time.current)
  end

  private

  def set_borrowing
    @borrowing = Borrowing.find(params[:id])
  end

  def borrowing_params
    params.expect(borrowing: [ :book_id ])
  end
end

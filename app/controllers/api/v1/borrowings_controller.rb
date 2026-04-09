class Api::V1::BorrowingsController < ApplicationController
  before_action :set_borrowing, only: :return

  def index
    @borrowings = policy_scope(Borrowing).active.includes(:book)
    render json: @borrowings.map { |b|
      {
        id: b.id,
        book_id: b.book_id,
        book_title: b.book.title,
        borrowed_at: b.borrowed_at,
        due_date: b.due_date,
        overdue: b.overdue?
      }
    }
  end

  def create
    @borrowing = Borrowing.new(borrowing_params)
    @borrowing.user = current_user
    @borrowing.borrowed_at = Time.current
    authorize @borrowing

    if @borrowing.save
      render json: {
        id: @borrowing.id,
        book_id: @borrowing.book_id,
        borrowed_at: @borrowing.borrowed_at,
        due_date: @borrowing.due_date
      }, status: :created
    else
      render json: @borrowing.errors, status: :unprocessable_entity
    end
  end

  def return
    authorize @borrowing
    @borrowing.update!(returned_at: Time.current)
    render json: { id: @borrowing.id, returned_at: @borrowing.returned_at }
  end

  private

  def set_borrowing
    @borrowing = Borrowing.find(params[:id])
  end

  def borrowing_params
    params.expect(borrowing: [ :book_id ])
  end
end

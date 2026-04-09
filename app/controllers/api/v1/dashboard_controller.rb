class Api::V1::DashboardController < ApplicationController
  def show
    authorize :dashboard

    if current_user.librarian?
      @librarian = true
      @total_books = Book.count
      @borrowed_count = Borrowing.active.count
      @due_today = Borrowing.active.where(borrowed_at: 14.days.ago.all_day).includes(:book, :user)
      @overdue_members = User.where(
        id: Borrowing.active.where("borrowed_at < ?", 14.days.ago.beginning_of_day).select(:user_id)
      ).distinct
    else
      @borrowings = Borrowing.active.where(user: current_user).includes(:book)
    end
  end
end

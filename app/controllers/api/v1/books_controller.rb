class Api::V1::BooksController < ApplicationController
  before_action :set_book, only: %i[update destroy]

  def index
    @books = policy_scope(Book)
  end

  def search
    @books = policy_scope(Book).search(params[:q])
  end

  def create
    @book = Book.new(book_params)
    authorize @book
    if @book.save
      render :create, status: :created
    else
      render json: @book.errors, status: :unprocessable_content
    end
  end

  def update
    authorize @book
    if @book.update(book_params)
      render :update
    else
      render json: @book.errors, status: :unprocessable_content
    end
  end

  def destroy
    authorize @book
    @book.destroy
    head :no_content
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def book_params
    params.expect(book: [ :title, :author, :genre, :isbn, :total_copies ])
  end
end

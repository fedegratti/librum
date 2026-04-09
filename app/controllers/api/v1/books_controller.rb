class Api::V1::BooksController < ApplicationController
  before_action :set_book, only: %i[update destroy]

  def index
    @books = policy_scope(Book)
    render json: @books
  end

  def search
    @books = policy_scope(Book).search(params[:q])
    render json: @books
  end

  def create
    @book = Book.new(book_params)
    authorize @book
    if @book.save
      render json: @book, status: :created
    else
      render json: @book.errors, status: :unprocessable_entity
    end
  end

  def update
    authorize @book
    if @book.update(book_params)
      render json: @book
    else
      render json: @book.errors, status: :unprocessable_entity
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

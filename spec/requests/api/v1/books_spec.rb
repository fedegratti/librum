require 'rails_helper'

RSpec.describe "Api::V1::Books", type: :request do
  let(:member)    { create(:user, role: :member) }
  let(:librarian) { create(:user, role: :librarian) }
  let(:book)      { create(:book) }

  describe "GET /index" do
    it "renders a successful response" do
      book
      get api_v1_books_url, headers: sign_in(member)
      expect(response).to be_successful
    end
  end

  describe "POST /create" do
    it "creates a new Book" do
      expect {
        post api_v1_books_url,
          params: { book: FactoryBot.attributes_for(:book) },
          headers: sign_in(librarian)
      }.to change(Book, :count).by(1)
    end

    it "returns forbidden for members" do
      post api_v1_books_url,
        params: { book: FactoryBot.attributes_for(:book) },
        headers: sign_in(member)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "PATCH /update" do
    it "updates the requested book" do
      patch api_v1_book_url(book),
        params: { book: { title: "Updated Title" } },
        headers: sign_in(librarian)
      expect(book.reload.title).to eq("Updated Title")
    end

    it "returns forbidden for members" do
      patch api_v1_book_url(book),
        params: { book: { title: "Updated Title" } },
        headers: sign_in(member)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "GET /search" do
    let!(:ruby_book)   { create(:book, title: "The Ruby Way", author: "Fulton", genre: "Programming") }
    let!(:other_book)  { create(:book, title: "Clean Code", author: "Martin", genre: "Programming") }

    it "returns books matching by title" do
      get search_api_v1_books_url, params: { q: "Ruby" }, headers: sign_in(member)
      expect(response).to be_successful
      expect(JSON.parse(response.body).map { |b| b["id"] }).to contain_exactly(ruby_book.id)
    end

    it "returns books matching by author" do
      get search_api_v1_books_url, params: { q: "Martin" }, headers: sign_in(member)
      expect(JSON.parse(response.body).map { |b| b["id"] }).to contain_exactly(other_book.id)
    end

    it "returns books matching by genre" do
      get search_api_v1_books_url, params: { q: "Programming" }, headers: sign_in(member)
      expect(JSON.parse(response.body).map { |b| b["id"] }).to contain_exactly(ruby_book.id, other_book.id)
    end

    it "returns empty when no match" do
      get search_api_v1_books_url, params: { q: "nonexistent" }, headers: sign_in(member)
      expect(JSON.parse(response.body)).to be_empty
    end
  end

  describe "DELETE /destroy" do
    it "destroys the requested book" do
      book
      expect {
        delete api_v1_book_url(book), headers: sign_in(librarian)
      }.to change(Book, :count).by(-1)
    end

    it "returns forbidden for members" do
      delete api_v1_book_url(book), headers: sign_in(member)
      expect(response).to have_http_status(:forbidden)
    end
  end
end

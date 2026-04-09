require 'rails_helper'

RSpec.describe "Api::V1::Borrowings", type: :request do
  let(:member)    { create(:user, role: :member) }
  let(:librarian) { create(:user, role: :librarian) }
  let(:book)      { create(:book, total_copies: 3) }

  describe "GET /index" do
    let!(:my_borrowing) { create(:borrowing, user: member, book: book, borrowed_at: Time.current, returned_at: nil) }
    let!(:other_borrowing) { create(:borrowing, user: create(:user), book: create(:book), borrowed_at: Time.current, returned_at: nil) }
    let!(:returned_borrowing) { create(:borrowing, user: member, book: create(:book), borrowed_at: 1.month.ago, returned_at: 1.week.ago) }

    it "returns only the member's active borrowings" do
      get api_v1_borrowings_url, headers: sign_in(member)
      expect(response).to be_successful
      ids = JSON.parse(response.body).map { |b| b["id"] }
      expect(ids).to contain_exactly(my_borrowing.id)
    end

    it "includes due_date and overdue fields" do
      get api_v1_borrowings_url, headers: sign_in(member)
      borrowing_json = JSON.parse(response.body).first
      expect(Time.zone.parse(borrowing_json["due_date"]).to_date).to eq(Date.current + 14.days)
      expect(borrowing_json["overdue"]).to eq(false)
    end

    it "returns all active borrowings for a librarian" do
      get api_v1_borrowings_url, headers: sign_in(librarian)
      expect(response).to be_successful
      ids = JSON.parse(response.body).map { |b| b["id"] }
      expect(ids).to contain_exactly(my_borrowing.id, other_borrowing.id)
    end

    it "returns unauthorized without auth" do
      get api_v1_borrowings_url
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /create" do
    it "creates a borrowing for the current member" do
      expect {
        post api_v1_borrowings_url,
          params: { borrowing: { book_id: book.id } },
          headers: sign_in(member)
      }.to change(Borrowing, :count).by(1)
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["book_id"]).to eq(book.id)
      expect(Time.zone.parse(body["due_date"]).to_date).to eq(Date.current + 14.days)
    end

    it "sets borrowed_at to today" do
      post api_v1_borrowings_url,
        params: { borrowing: { book_id: book.id } },
        headers: sign_in(member)
      expect(Time.zone.parse(JSON.parse(response.body)["borrowed_at"]).to_date).to eq(Date.current)
    end

    it "rejects duplicate active borrowing of the same book" do
      create(:borrowing, user: member, book: book, borrowed_at: Time.current, returned_at: nil)
      post api_v1_borrowings_url,
        params: { borrowing: { book_id: book.id } },
        headers: sign_in(member)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "rejects borrowing when no copies available" do
      book.update!(total_copies: 1)
      create(:borrowing, user: create(:user), book: book, borrowed_at: Time.current, returned_at: nil)
      post api_v1_borrowings_url,
        params: { borrowing: { book_id: book.id } },
        headers: sign_in(member)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "allows borrowing after a previous borrowing was returned" do
      create(:borrowing, user: member, book: book, borrowed_at: 1.month.ago, returned_at: 1.week.ago)
      post api_v1_borrowings_url,
        params: { borrowing: { book_id: book.id } },
        headers: sign_in(member)
      expect(response).to have_http_status(:created)
    end

    it "returns forbidden for librarians" do
      post api_v1_borrowings_url,
        params: { borrowing: { book_id: book.id } },
        headers: sign_in(librarian)
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "PATCH /return" do
    let!(:borrowing) { create(:borrowing, user: member, book: book, borrowed_at: 1.week.ago, returned_at: nil) }

    it "marks the borrowing as returned" do
      patch return_api_v1_borrowing_url(borrowing), headers: sign_in(librarian)
      expect(response).to be_successful
      expect(Time.zone.parse(JSON.parse(response.body)["returned_at"]).to_date).to eq(Date.current)
      expect(borrowing.reload.returned_at.to_date).to eq(Date.current)
    end

    it "frees up a copy for new borrowings" do
      book.update!(total_copies: 1)
      patch return_api_v1_borrowing_url(borrowing), headers: sign_in(librarian)
      # Now another member can borrow
      post api_v1_borrowings_url,
        params: { borrowing: { book_id: book.id } },
        headers: sign_in(create(:user, role: :member))
      expect(response).to have_http_status(:created)
    end

    it "returns forbidden for members" do
      patch return_api_v1_borrowing_url(borrowing), headers: sign_in(member)
      expect(response).to have_http_status(:forbidden)
    end
  end
end

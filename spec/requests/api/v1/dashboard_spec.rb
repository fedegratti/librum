require 'rails_helper'

RSpec.describe "Api::V1::Dashboard", type: :request do
  let(:member)    { create(:user, role: :member) }
  let(:librarian) { create(:user, role: :librarian) }

  describe "GET /api/v1/dashboard" do
    it "returns unauthorized without auth" do
      get api_v1_dashboard_url
      expect(response).to have_http_status(:unauthorized)
    end

    context "as a librarian" do
      let!(:book1)   { create(:book, total_copies: 3) }
      let!(:book2)   { create(:book, total_copies: 2) }
      let!(:active_borrowing) do
        create(:borrowing, user: member, book: book1, borrowed_at: Time.current, returned_at: nil)
      end
      let!(:due_today_borrowing) do
        create(:borrowing, user: member, book: book2, borrowed_at: 14.days.ago, returned_at: nil)
      end
      let!(:overdue_member) { create(:user, role: :member) }
      let!(:overdue_borrowing) do
        create(:borrowing, user: overdue_member, book: create(:book), borrowed_at: 20.days.ago, returned_at: nil)
      end
      let!(:returned_borrowing) do
        create(:borrowing, user: member, book: create(:book), borrowed_at: 1.month.ago, returned_at: 1.week.ago)
      end

      it "returns a successful response" do
        get api_v1_dashboard_url, headers: sign_in(librarian)
        expect(response).to be_successful
      end

      it "returns total_books count" do
        get api_v1_dashboard_url, headers: sign_in(librarian)
        body = JSON.parse(response.body)
        expect(body["total_books"]).to eq(Book.count)
      end

      it "returns borrowed_count of active borrowings" do
        get api_v1_dashboard_url, headers: sign_in(librarian)
        body = JSON.parse(response.body)
        expect(body["borrowed_count"]).to eq(3)
      end

      it "returns borrowings due today" do
        get api_v1_dashboard_url, headers: sign_in(librarian)
        body = JSON.parse(response.body)
        due_ids = body["due_today"].map { |b| b["id"] }
        expect(due_ids).to include(due_today_borrowing.id)
      end

      it "returns members with overdue books" do
        get api_v1_dashboard_url, headers: sign_in(librarian)
        body = JSON.parse(response.body)
        overdue_ids = body["overdue_members"].map { |m| m["id"] }
        expect(overdue_ids).to include(overdue_member.id)
        expect(overdue_ids).not_to include(member.id)
      end

      it "does not include returned borrowings in borrowed_count" do
        get api_v1_dashboard_url, headers: sign_in(librarian)
        body = JSON.parse(response.body)
        # 3 active, 1 returned — should only count active
        expect(body["borrowed_count"]).to eq(3)
      end
    end

    context "as a member" do
      let!(:my_book)    { create(:book) }
      let!(:other_book) { create(:book) }
      let!(:my_borrowing) do
        create(:borrowing, user: member, book: my_book, borrowed_at: Time.current, returned_at: nil)
      end
      let!(:overdue_borrowing) do
        create(:borrowing, user: member, book: other_book, borrowed_at: 20.days.ago, returned_at: nil)
      end
      let!(:other_user_borrowing) do
        create(:borrowing, user: create(:user), book: create(:book), borrowed_at: Time.current, returned_at: nil)
      end
      let!(:returned_borrowing) do
        create(:borrowing, user: member, book: create(:book), borrowed_at: 1.month.ago, returned_at: 1.week.ago)
      end

      it "returns a successful response" do
        get api_v1_dashboard_url, headers: sign_in(member)
        expect(response).to be_successful
      end

      it "returns only the member's active borrowings" do
        get api_v1_dashboard_url, headers: sign_in(member)
        body = JSON.parse(response.body)
        ids = body["borrowings"].map { |b| b["id"] }
        expect(ids).to contain_exactly(my_borrowing.id, overdue_borrowing.id)
      end

      it "includes due_date for each borrowing" do
        get api_v1_dashboard_url, headers: sign_in(member)
        body = JSON.parse(response.body)
        borrowing = body["borrowings"].find { |b| b["id"] == my_borrowing.id }
        expect(Time.zone.parse(borrowing["due_date"]).to_date).to eq(Date.current + 14.days)
      end

      it "flags overdue borrowings" do
        get api_v1_dashboard_url, headers: sign_in(member)
        body = JSON.parse(response.body)
        overdue = body["borrowings"].find { |b| b["id"] == overdue_borrowing.id }
        expect(overdue["overdue"]).to eq(true)
      end

      it "does not include returned borrowings" do
        get api_v1_dashboard_url, headers: sign_in(member)
        body = JSON.parse(response.body)
        ids = body["borrowings"].map { |b| b["id"] }
        expect(ids).not_to include(returned_borrowing.id)
      end

      it "does not include other users' borrowings" do
        get api_v1_dashboard_url, headers: sign_in(member)
        body = JSON.parse(response.body)
        ids = body["borrowings"].map { |b| b["id"] }
        expect(ids).not_to include(other_user_borrowing.id)
      end

      it "does not return librarian dashboard fields" do
        get api_v1_dashboard_url, headers: sign_in(member)
        body = JSON.parse(response.body)
        expect(body).not_to have_key("total_books")
        expect(body).not_to have_key("borrowed_count")
        expect(body).not_to have_key("due_today")
        expect(body).not_to have_key("overdue_members")
      end
    end
  end
end

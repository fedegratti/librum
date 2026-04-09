require 'rails_helper'

RSpec.describe Borrowing, type: :model do
  let(:member) { create(:user, role: :member) }
  let(:book)   { create(:book, total_copies: 3) }
  let(:borrowing) { build(:borrowing, user: member, book: book, borrowed_at: Date.current, returned_at: nil) }

  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:book) }
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(borrowing).to be_valid
    end

    it 'is not valid without a borrowed_at date' do
      borrowing.borrowed_at = nil
      expect(borrowing).not_to be_valid
    end

    it 'does not allow borrowing the same book twice while still active' do
      create(:borrowing, user: member, book: book, borrowed_at: Date.current, returned_at: nil)
      duplicate = build(:borrowing, user: member, book: book, borrowed_at: Date.current, returned_at: nil)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:book_id]).to include('has already been borrowed by this user')
    end

    it 'allows borrowing the same book again after returning it' do
      create(:borrowing, user: member, book: book, borrowed_at: 1.month.ago, returned_at: 1.week.ago)
      new_borrowing = build(:borrowing, user: member, book: book, borrowed_at: Date.current, returned_at: nil)
      expect(new_borrowing).to be_valid
    end

    it 'does not allow borrowing when no copies are available' do
      book.update!(total_copies: 1)
      create(:borrowing, user: create(:user), book: book, borrowed_at: Date.current, returned_at: nil)
      borrowing = build(:borrowing, user: member, book: book, borrowed_at: Date.current, returned_at: nil)
      expect(borrowing).not_to be_valid
      expect(borrowing.errors[:base]).to include('no copies available')
    end

    it 'allows borrowing when returned copies free up availability' do
      book.update!(total_copies: 1)
      create(:borrowing, user: create(:user), book: book, borrowed_at: 1.month.ago, returned_at: 1.week.ago)
      expect(borrowing).to be_valid
    end
  end

  describe '#due_date' do
    it 'returns 2 weeks from the borrowed_at date' do
      borrowing.borrowed_at = Date.new(2026, 4, 1)
      expect(borrowing.due_date).to eq(Date.new(2026, 4, 15))
    end
  end

  describe '#returned?' do
    it 'returns true when returned_at is present' do
      borrowing.returned_at = Date.current
      expect(borrowing).to be_returned
    end

    it 'returns false when returned_at is nil' do
      borrowing.returned_at = nil
      expect(borrowing).not_to be_returned
    end
  end

  describe '#overdue?' do
    it 'returns true when active and past due date' do
      borrowing.borrowed_at = 3.weeks.ago.to_date
      borrowing.returned_at = nil
      expect(borrowing).to be_overdue
    end

    it 'returns false when still within due period' do
      borrowing.borrowed_at = 1.week.ago.to_date
      borrowing.returned_at = nil
      expect(borrowing).not_to be_overdue
    end

    it 'returns false when already returned even if past due' do
      borrowing.borrowed_at = 3.weeks.ago.to_date
      borrowing.returned_at = Date.current
      expect(borrowing).not_to be_overdue
    end
  end

  describe 'scopes' do
    let!(:active_borrowing)   { create(:borrowing, user: member, book: book, borrowed_at: Date.current, returned_at: nil) }
    let!(:returned_borrowing) { create(:borrowing, user: create(:user), book: create(:book), borrowed_at: 1.month.ago, returned_at: 1.week.ago) }
    let!(:overdue_borrowing)  { create(:borrowing, user: create(:user), book: create(:book), borrowed_at: 3.weeks.ago, returned_at: nil) }

    describe '.active' do
      it 'returns only unreturned borrowings' do
        expect(described_class.active).to contain_exactly(active_borrowing, overdue_borrowing)
      end
    end

    describe '.overdue' do
      it 'returns only active borrowings past their due date' do
        expect(described_class.overdue).to contain_exactly(overdue_borrowing)
      end
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:borrowing)).to be_valid
    end
  end
end

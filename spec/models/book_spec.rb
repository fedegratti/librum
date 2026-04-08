require 'rails_helper'

RSpec.describe Book, type: :model do
  let (:book) { FactoryBot.build(:book) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(book).to be_valid
    end

    it 'is not valid without a title' do
      book.title = nil
      expect(book).not_to be_valid
    end

    it 'is not valid without an author' do
      book.author = nil
      expect(book).not_to be_valid
    end

    it 'is not valid without a genre' do
      book.genre = nil
      expect(book).not_to be_valid
    end

    it 'is not valid without an isbn' do
      book.isbn = nil
      expect(book).not_to be_valid
    end

    it 'is not valid with a duplicate isbn' do
      FactoryBot.create(:book, isbn: book.isbn)
      expect(book).not_to be_valid
    end

    it 'is not valid with a negative total_copies' do
      book.total_copies = -1
      expect(book).not_to be_valid
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(book).to be_valid
    end
  end
end

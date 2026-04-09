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

  describe 'scopes' do
    describe '.search' do
      let!(:ruby_book)  { FactoryBot.create(:book, title: "The Ruby Way", author: "Fulton", genre: "Programming") }
      let!(:clean_book) { FactoryBot.create(:book, title: "Clean Code", author: "Martin", genre: "Software") }

      it 'finds books by title' do
        expect(Book.search("Ruby")).to contain_exactly(ruby_book)
      end

      it 'finds books by author' do
        expect(Book.search("Martin")).to contain_exactly(clean_book)
      end

      it 'finds books by genre' do
        expect(Book.search("Programming")).to contain_exactly(ruby_book)
      end

      it 'is case-insensitive' do
        expect(Book.search("ruby")).to contain_exactly(ruby_book)
      end

      it 'returns empty when no match' do
        expect(Book.search("nonexistent")).to be_empty
      end
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(book).to be_valid
    end
  end
end

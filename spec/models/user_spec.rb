require 'rails_helper'

RSpec.describe User, type: :model do
  let(:user) { FactoryBot.build(:user) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(user).to be_valid
    end

    it 'is not valid without a name' do
      user.name = nil
      expect(user).not_to be_valid
    end

    it 'is not valid without an email address' do
      user.email_address = nil
      expect(user).not_to be_valid
    end

    it 'is not valid with a duplicate email address' do
      FactoryBot.create(:user, email_address: user.email_address)
      expect(user).not_to be_valid
    end

    it 'is not valid with a short password' do
      user.password_digest = 'short'
      expect(user).not_to be_valid
    end
  end

  describe 'roles' do
    it 'can be a member' do
      user.role = :member
      expect(user.role).to eq('member')
    end

    it 'can be a librarian' do
      user.role = :librarian
      expect(user.role).to eq('librarian')
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(user).to be_valid
    end
  end
end

require 'rails_helper'

RSpec.describe UserPolicy, type: :policy do
  subject { described_class }

  let(:librarian)    { build(:user, role: :librarian) }
  let(:member)       { build(:user, role: :member) }
  let(:other_member) { build(:user, role: :member) }

  permissions ".scope" do
    it "returns all records for librarians" do
      scope = double(all: :all_records)
      expect(described_class::Scope.new(librarian, scope).resolve).to eq(:all_records)
    end

    it "returns only own record for members" do
      scope = double(where: :own_records)
      expect(described_class::Scope.new(member, scope).resolve).to eq(:own_records)
    end
  end

  permissions :show? do
    it { is_expected.to permit(librarian, other_member) }
    it { is_expected.to permit(member, member) }
    it { is_expected.not_to permit(member, other_member) }
  end

  permissions :create? do
    it { is_expected.to permit(librarian, other_member) }
    it { is_expected.not_to permit(member, other_member) }
  end

  permissions :update? do
    it { is_expected.to permit(librarian, other_member) }
    it { is_expected.to permit(member, member) }
    it { is_expected.not_to permit(member, other_member) }
  end

  permissions :destroy? do
    it { is_expected.to permit(librarian, other_member) }
    it { is_expected.to permit(member, member) }
    it { is_expected.not_to permit(member, other_member) }
  end
end

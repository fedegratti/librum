class UserPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.librarian?
        scope.all
      else
        scope.where(id: user.id)  # regular users can only see themselves
      end
    end
  end

  def index?
    librarian?
  end

  def show?
    librarian? || user == record
  end

  def create?
    librarian?
  end

  def update?
    librarian? || user == record
  end

  def destroy?
    librarian? || user == record
  end

  private

  def librarian?
    user.librarian?
  end
end

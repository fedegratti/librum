class BookPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

  def index?
    true
  end

  def create?
    librarian?
  end

  def update?
    librarian?
  end

  def destroy?
    librarian?
  end
end

class BorrowingPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.librarian?
        scope.all
      else
        scope.where(user: user)
      end
    end
  end

  def create?
    user.member?
  end

  def return?
    librarian?
  end
end

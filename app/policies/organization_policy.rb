class OrganizationPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(id: user.organization_id)
    end
  end

  def show?
    user.admin? || user.organization_id == record.id
  end

  def create?
    user.admin?
  end

  def update?
    user.admin?
  end

  def destroy?
    user.admin?
  end
end

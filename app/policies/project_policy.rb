class ProjectPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user.role.name == "Admin"
        scope.where(organization_id: user.organization_id)
      else
        scope.joins(:project_memberships).where(project_memberships: { user_id: user.id })
      end
    end
  end

  def show?
    return true if admin?
    record.memberships.exists?(user_id: user.id)
  end

  def create?
    admin?
  end

  def update?
    admin?
  end

  def destroy?
    admin?
  end

  private 

  def admin?
    user.role.name == "Admin"
  end
end

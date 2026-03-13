class TaskPolicy < ApplicationPolicy
  def create?
    user.project_manager?
  end

  def update?
    if changing_task_status
      (record.assignee_id == user.id) || (record.qa_id == user.id)
    else
      user.project_manager?
    end
  end

  def destroy?
    user.project_manager?
  end

  def move?
    update?
  end

  private

  def changing_task_status
    record.saved_change_to_status?
  end
end

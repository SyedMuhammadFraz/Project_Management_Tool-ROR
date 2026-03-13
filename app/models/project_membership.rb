class ProjectMembership < ApplicationRecord
  belongs_to :project
  belongs_to :user

  after_create_commit :enqueue_user_added_to_project

  private

  def enqueue_user_added_to_project
    ProjectMemberAddedJob.perform_later(user.id, project.id)
  end
end

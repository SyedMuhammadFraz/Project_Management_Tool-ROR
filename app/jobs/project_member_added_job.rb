class ProjectMemberAddedJob < ApplicationJob
  queue_as :default

  def perform(user_id, project_id)
    user = User.find(user_id)
    project = Project.find(project_id)
    ProjectMailer.with(user: user, project: project).member_added.deliver_later
  end
end

class TaskAssignmentNotificationJob < ApplicationJob
  queue_as :default

  def perform(task_id)
    task = Task.find(task_id)
    project = task.project

    send_notification(task.assignee, task, project) if task.assignee_id
    send_notification(task.qa, task, project) if task.qa_id
  end

  private

  def send_notification(user, task, project)
    TaskMailer.with(user: user, task: task, project: project).task_assignment_notification.deliver_later
  end
end

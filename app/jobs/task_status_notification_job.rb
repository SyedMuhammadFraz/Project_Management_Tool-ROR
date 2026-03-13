class TaskStatusNotificationJob < ApplicationJob
  queue_as :default

  def perform(task_id, status)
    task = Task.find(task_id)

    case status
    when "requested_changes"
      send_notification(task.assignee, task) if task.assignee.present?
    when "ready_for_QA"
      send_notification(task.qa, task) if task.qa.present?
    end
  end

  private

  def send_notification(user, task)
    UserTaskStatusNotifierMailer.with(user: user, task: task).status_changed.deliver_later
  end
end

class UserTaskStatusNotifierMailer < ApplicationMailer
  def status_changed
    @user = params[:user]
    @task = params[:task]
    mail(to: @user.email, subject: "Task status updated: #{@task.title}")
  end
end

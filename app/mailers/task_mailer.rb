class TaskMailer < ApplicationMailer
  def task_assignment_notification
    @user = params[:user]
    @task = params[:task]
    @project = params[:project]
    mail(to: @user.email, subject: "New Task Assigned: #{@task.title} in Project #{@project.name}")
  end
end

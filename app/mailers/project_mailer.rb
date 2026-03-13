class ProjectMailer < ApplicationMailer
  def member_added
    @user = params[:user]
    @project = params[:project]
    mail(to: @user.email, subject: "You've been added to #{@project.name}")
  end
end

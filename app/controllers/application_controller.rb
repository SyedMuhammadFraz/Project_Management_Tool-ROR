class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  allow_browser versions: :modern
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name])
    devise_parameter_sanitizer.permit(:accept_invitation, keys: [:name])
  end

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_to(request.referrer || root_path)
  end

  private

  def set_organization
    @organization = current_user.organization
  end

  def set_project
    return unless @organization.present?
    project_id = params[:project_id] || (params[:controller] == "projects" && params[:id])
    @project = @organization.projects.find(project_id) if project_id
  end

  def set_task
    return unless @project.present?

    task_id = params[:task_id] || (params[:controller] == "tasks" && params[:id])
    @task = @project.tasks.find(task_id) if task_id
  end
end

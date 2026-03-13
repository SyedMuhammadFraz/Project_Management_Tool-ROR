class ProjectsController < ApplicationController
  include CompulsoryBeforeable
  skip_before_action :set_project, only: %i[new index create]
  skip_before_action :set_task
  before_action :authorize_project, only: %i[edit update destroy]

  def index
    @q = policy_scope(Project).ransack(params[:q])
    @projects = @q.result(distinct: true).page(params[:page]).per(10)
  end

  def show
    @members = @project.users
  end

  def new
    @project = build_project
    authorize @project
  end

  def create
    @project = build_project(project_params)
    authorize @project
    if @project.save
      redirect_to organization_projects_path(@organization), notice: "Project created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @project.update(project_params)
      redirect_to organization_projects_path(@organization), notice: "Project updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @project.destroy
    redirect_to organization_projects_path, notice: "Project deleted."
  end

  private

  def project_params
    params.require(:project).permit(:name, :description, :organization_id, user_ids: [])
  end

  def authorize_project
    authorize @project
  end

  def build_project(attrs = {})
    @organization.projects.build(attrs)
  end
end

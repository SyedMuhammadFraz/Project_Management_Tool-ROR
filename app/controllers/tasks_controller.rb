class TasksController < ApplicationController
  include CompulsoryBeforeable
  skip_before_action :set_task, except: %i[show edit update destroy move]
  before_action :authorize_task, only: %i[edit update destroy move]

  def index
    @q = @project.tasks.ransack(params[:q])
    @tasks = @q.result.distinct(true).page(params[:page]).per(10)

    @project_qas = @project.users.joins(:role).where(roles: { name: "QA" })
    @project_assignees = @project.users

    respond_to do |format|
      format.html
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "tasks",
          partial: "tasks/table",
          locals: { tasks: @tasks }
        )
      end
    end
  end

  def show
    @comment = @task.comments.build
  end

  def new
    @task = build_task
    authorize @task
  end

  def create
    @task = build_task(task_params)
    authorize @task
    if @task.save
      redirect_to organization_project_tasks_path(@organization, @project), notice: "Task created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @task.update(task_params)
      redirect_to [@organization, @project, @task], notice: "Task updated successfully."
    else
      flash.now[:alert] = @task.errors.full_messages.to_sentence
      render action: (params.dig(:task, :status).present? ? :show : :edit),
      status: :unprocessable_entity
    end
  end

  def move
    if @task.update(status: params[:status])
      @tasks_by_status = @project.tasks.group_by(&:status)
      flash.now[:notice] = "Task moved!"
      respond_to do |format|
        format.turbo_stream do
          turbo_stream.replace "flash", partial: "shared/flash_messages"
        end
        format.html { redirect_to organization_project_path(@organization, @project), notice: "Task moved!" }
      end
    else
      head :unprocessable_entity
    end
  end

  def destroy
    @task.destroy
    redirect_to organization_project_tasks_path(@organization, @project), notice: "Task deleted successfully."
  end

  private

  def authorize_task
    authorize @task
  end

  def task_params
    params.require(:task).permit(:title, :description, :assignee_id, :qa_id, :parent_task_id, :status, :due_date, :file, :estimated_time, :remaining_time_human, :update_reason)
  end

  def build_task(attrs = {})
    @project.tasks.build(attrs)
  end
end

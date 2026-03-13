class CommentsController < ApplicationController
  include CompulsoryBeforeable
  before_action :set_comment, only: [:edit, :update, :destroy]

  def create
    @comment = task_comment.build(comment_params)
    if @comment.save
      flash.now[:notice] = "Comment added!"
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to [@task.project.organization, @task.project, @task], notice: "Comment added." }
      end
    else
      respond_to do |format|
        format.turbo_stream { render :new, status: :unprocessable_entity }
        format.html { redirect_to [@task.project.organization, @task.project, @task], alert: "Comment could not be added." }
      end
    end
  end

  def edit
    render partial: "comments/form", locals: { comment: @comment }
  end

  def update
    if @comment.update(comment_params)
      flash.now[:notice] = "Comment updated!"
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to organization_project_task_path(@task.project.organization, @task.project, @task), notice: "Comment updated" }
      end
    else
      respond_to do |format|
        format.turbo_stream { render :edit, status: :unprocessable_entity }
        format.html { redirect_to [@task.project.organization, @task.project, @task], status: :unprocessable_entity }
      end
    end
  end

  def destroy
    if @comment.user == current_user
      @comment.destroy
      flash.now[:notice] = "Comment deleted!"
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.remove("comment_#{@comment.id}"),
            turbo_stream.replace("flash", partial: "shared/flash_messages")
          ]
        end
        format.html { redirect_to organization_project_task_path(@task.project.organization, @task.project, @task), notice: "Comment deleted." }
      end
    else
      redirect_to organization_project_task_path(@task.project.organization, @task.project, @task), alert: 'You can only delete your own comments.'
    end
  end

  private

  def set_comment
    @comment = task_comment.find(params[:id])
    authorize @comment
  end

  def task_comment
    @task.comments
  end

  def comment_params
    params.require(:comment).permit(:content, :user_id)
  end
end

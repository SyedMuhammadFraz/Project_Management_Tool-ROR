class WorkLogsController < ApplicationController
  include CompulsoryBeforeable
  before_action :set_work_log, only: [ :edit, :update, :destroy ]

  def new
    @work_log = build_work_log
    @work_log.date_started ||= Date.today
  end

  def create
    @work_log = build_work_log(work_log_params)
    if @work_log.save
      flash.now[:notice] = "Worklog created!"
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to [@organization, @project, @task], notice: "Work log added." }
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @work_log.update(work_log_params)
      flash.now[:notice] = "Worklog updated!"
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to [@organization, @project, @task], notice: "Work log updated." }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @work_log.destroy
    flash.now[:notice] = "Worklog deleted!"
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to [@organization, @project, @task], notice: "Work log deleted." }
    end
  end

  private

  def set_work_log
    @work_log = @task.work_logs.find(params[:id])
    authorize @work_log
  end

  def work_log_params
    params.require(:work_log).permit(:description, :time_spent_human, :date_started, :remaining_time_human, :user_id)
  end

  def build_work_log(attrs = {})
    @task.work_logs.build(attrs)
  end
end

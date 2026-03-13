class DashboardsController < ApplicationController
  def show
    @tasks_by_status = current_user
      .assigned_tasks
      .includes(:project, :qa)
      .group_by(&:status)
  end
end

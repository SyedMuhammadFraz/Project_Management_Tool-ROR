class AddEstimatedTimeToTask < ActiveRecord::Migration[8.0]
  def change
    add_column :tasks, :estimated_time, :integer, default: 0
  end
end

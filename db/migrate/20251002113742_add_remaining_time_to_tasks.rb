class AddRemainingTimeToTasks < ActiveRecord::Migration[8.0]
  def change
    add_column :tasks, :remaining_time, :integer
  end
end

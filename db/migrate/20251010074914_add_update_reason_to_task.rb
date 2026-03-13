class AddUpdateReasonToTask < ActiveRecord::Migration[8.0]
  def change
    add_column :tasks, :update_reason, :text
  end
end

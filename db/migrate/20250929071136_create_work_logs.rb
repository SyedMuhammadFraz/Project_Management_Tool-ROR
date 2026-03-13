class CreateWorkLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :work_logs do |t|
      t.references :user, null: false, foreign_key: true
      t.references :task, null: false, foreign_key: true
      t.integer :time_spent
      t.date :date_started
      t.text :description

      t.timestamps
    end
  end
end

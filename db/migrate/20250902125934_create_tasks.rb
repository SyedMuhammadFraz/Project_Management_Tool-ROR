class CreateTasks < ActiveRecord::Migration[8.0]
  def change
    create_table :tasks do |t|
      t.string :title, null: false
      t.text :description
      t.references :project, null: false, foreign_key: true
      t.integer :assignee_id, index: true
      t.integer :qa_id, index: true
      t.integer :parent_task_id, index: true
      t.integer :status, default: 0, null: false

      t.timestamps
    end

    add_foreign_key :tasks, :tasks, column: :parent_task_id
    add_foreign_key :tasks, :users, column: :assignee_id
    add_foreign_key :tasks, :users, column: :qa_id
  end
end

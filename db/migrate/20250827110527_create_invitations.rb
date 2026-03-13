class CreateInvitations < ActiveRecord::Migration[8.0]
  def change
    create_table :invitations do |t|
      t.string :email
      t.string :token
      t.references :role, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      t.string :status

      t.timestamps
    end
    add_index :invitations, :token
  end
end

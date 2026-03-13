class ChangeInvitationStatusToInteger < ActiveRecord::Migration[8.0]
  def change
    remove_column :invitations, :status, :string
    add_column :invitations, :status, :integer, default: 0, null: false
  end
end

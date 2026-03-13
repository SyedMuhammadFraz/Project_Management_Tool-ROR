class Users::InvitationsController < Devise::InvitationsController
  before_action :authenticate_user!
  before_action :authorize_admin!, except: [:edit, :update, :destroy]

  def invite_resource
    super do |user|
      user.organization = current_user.organization
      user.role_id = params[:user][:role_id] || Role.find_by(name: "Team Member").id
    end
  end

  def edit
    super
  end

  private

  def authorize_admin!
    redirect_to root_path, alert: "Not authorized" unless current_user.role&.name == "Admin"
  end
end

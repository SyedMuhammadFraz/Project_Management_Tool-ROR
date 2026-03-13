class OrganizationsController < ApplicationController
  before_action :set_organization, only: %i[show edit update]
  before_action :authorize_organization, only: %i[edit update]

  def index
    @organizations = policy_scope(Organization)
  end

  def show
    @q = @organization.users.ransack(params[:q])
    @members = @q.result(distinct: true).where.not(invitation_accepted_at: nil)
    @invited_users = @q.result(distinct: true).where(invitation_accepted_at: nil)
  end

  def new
    if current_user.organization.present?
      redirect_to current_user.organization, alert: "You already have an organization."
    else
      @organization = Organization.new
    end
  end

  def create
    @organization = Organization.new(organization_params)
    authorize @organization

    if @organization.save
      current_user.update(organization: @organization)
      redirect_to @organization, notice: "Organization created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @organization.update(organization_params)
      redirect_to @organization, notice: "Organization updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def organization_params
    params.require(:organization).permit(:name)
  end

  def authorize_organization
    authorize @organization
  end
end

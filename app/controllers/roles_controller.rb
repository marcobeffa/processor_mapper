# app/controllers/roles_controller.rb
class RolesController < ApplicationController
  before_action :set_role, only: [ :show, :edit, :update, :destroy, :process_map ]

  def index
    @roles = Role.all
  end

  def show
    redirect_to process_map_role_path(@role)
  end

  def process_map
    @process_map_data = @role.to_process_map_json
  end

  def new
    @project = Project.find(params[:project_id]) # se lo passi così
    @role = Role.new
  end

  def create
    @role = Role.new(role_params)
    if @role.save
      redirect_to @role, notice: "Ruolo creato con successo."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @role.update(role_params)
      redirect_to @role, notice: "Ruolo aggiornato con successo."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @role.destroy
    redirect_to roles_url, notice: "Ruolo eliminato con successo."
  end

  private

  def set_role
    @role = Role.find(params[:id])
  end

  def role_params
    params.require(:role).permit(:name, :description, :color, :project_id)
  end
end

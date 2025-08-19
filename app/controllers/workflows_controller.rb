# app/controllers/workflows_controller.rb
class WorkflowsController < ApplicationController
  # before_action :set_role
  before_action :set_workflow, only: [ :show, :edit, :update, :destroy ]

  def index
    @workflows = @role.workflows.includes(:steps)
  end

  def show
  @role = @workflow.role
  end

  def new
    @workflow = @role.workflows.build
  end

  def create
    @workflow = @role.workflows.build(workflow_params)
    if @workflow.save
      redirect_to role_workflows_path(@role), notice: "Workflow creato con successo."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @workflow.update(workflow_params)
      redirect_to role_workflows_path(@role), notice: "Workflow aggiornato con successo."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @workflow.destroy
    redirect_to role_workflows_path(@role), notice: "Workflow eliminato con successo."
  end

  private

  def set_role
    @role = Role.find(params[:role_id])
  end

  def set_workflow
    @workflow = Workflow.find(params[:id])
  end

  def workflow_params
    params.require(:workflow).permit(:name, :description, :color)
  end
end

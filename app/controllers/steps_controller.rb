# app/controllers/steps_controller.rb
class StepsController < ApplicationController
  before_action :set_role_and_workflow, except: [ :update ]
  before_action :set_step, only: [ :edit, :update, :destroy ]

  def index
    @steps = @workflow.steps.includes(:workflows)
    @available_steps = Step.left_joins(:workflow_steps)
                          .where(workflow_steps: { id: nil })
                          .or(Step.joins(:workflow_steps)
                                  .where.not(workflow_steps: { workflow_id: @workflow.id }))
    @workflow_steps = @workflow.workflow_steps.includes(:step).order(:order_position)
  end

  def new
    @step = Step.new
  end

  def create
    @step = Step.new(step_params)

    if @step.save
      # Aggiungi automaticamente lo step al workflow corrente
      @workflow.workflow_steps.create!(
        step: @step,
        order_position: (@workflow.workflow_steps.maximum(:order_position) || 0) + 1
      )
      redirect_to role_workflow_steps_path(@role, @workflow),
                  notice: "Step creato e aggiunto al workflow con successo."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if params[:role_id] && params[:workflow_id]
      # Update normale da form
      set_role_and_workflow
      if @step.update(step_params)
        redirect_to role_workflow_steps_path(@role, @workflow),
                    notice: "Step aggiornato con successo."
      else
        render :edit, status: :unprocessable_entity
      end
    else
      # Update posizione via AJAX
      if @step.update(position_params)
        render json: { status: "success" }
      else
        render json: { status: "error", errors: @step.errors }
      end
    end
  end

  def destroy
    workflow_step = @workflow.workflow_steps.find_by(step: @step)
    workflow_step&.destroy

    # Se lo step non è usato in altri workflow, lo elimina completamente
    if @step.workflow_steps.count == 0
      @step.destroy
      message = "Step eliminato completamente (non utilizzato in altri workflow)."
    else
      message = "Step rimosso dal workflow (ancora utilizzato in altri workflow)."
    end

    redirect_to role_workflow_steps_path(@role, @workflow), notice: message
  end

  # Azione per aggiungere uno step esistente al workflow
  def add_existing
    step = Step.find(params[:step_id])

    unless @workflow.steps.include?(step)
      @workflow.workflow_steps.create!(
        step: step,
        order_position: (@workflow.workflow_steps.maximum(:order_position) || 0) + 1
      )
      redirect_to role_workflow_steps_path(@role, @workflow),
                  notice: "Step '#{step.name}' aggiunto al workflow."
    else
      redirect_to role_workflow_steps_path(@role, @workflow),
                  alert: "Step '#{step.name}' già presente in questo workflow."
    end
  end

  # Azione per riordinare gli step
  def reorder
    params[:step_ids].each_with_index do |step_id, index|
      @workflow.workflow_steps.find_by(step_id: step_id)&.update(order_position: index + 1)
    end

    render json: { status: "success" }
  end

  private

  def set_role_and_workflow
    @role = Role.find(params[:role_id])
    @workflow = @role.workflows.find(params[:workflow_id])
  end

  def set_step
    if params[:role_id] && params[:workflow_id]
      set_role_and_workflow
      @step = @workflow.steps.find(params[:id])
    else
      @step = Step.find(params[:id])
    end
  end

  def step_params
    params.require(:step).permit(:name, :description, :duration, :x_position, :y_position)
  end

  def position_params
    params.require(:step).permit(:x_position, :y_position)
  end
end

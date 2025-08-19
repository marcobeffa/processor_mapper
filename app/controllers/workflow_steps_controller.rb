# app/controllers/workflow_steps_controller.rb
class WorkflowStepsController < ApplicationController
  before_action :set_workflow
  before_action :set_step, only: [ :edit, :update, :destroy ]

 def index
  @steps = @workflow.steps.includes(:workflows)

  # Step non ancora usati da questo workflow
  @available_steps = Step.where.not(id: @workflow.steps.select(:id))

  @workflow_steps = @workflow.workflow_steps
                             .includes(:step)
                             .order(:order_position)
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
      redirect_to workflow_steps_path(@workflow),
                  notice: "Step creato e aggiunto al workflow con successo."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @step.update(step_params)
      redirect_to workflow_steps_path(@workflow),
                  notice: "Step aggiornato con successo."
    else
      render :edit, status: :unprocessable_entity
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

    redirect_to workflow_steps_path(@workflow), notice: message
  end

  # Azione per aggiungere uno step esistente al workflow
  def add_existing
    step = Step.find(params[:step_id])

    unless @workflow.steps.include?(step)
      @workflow.workflow_steps.create!(
        step: step,
        order_position: (@workflow.workflow_steps.maximum(:order_position) || 0) + 1
      )
      redirect_to workflow_steps_path(@workflow),
                  notice: "Step '#{step.name}' aggiunto al workflow."
    else
      redirect_to workflow_steps_path(@workflow),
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

  def set_workflow
    @workflow = Workflow.find(params[:workflow_id])
    @role = @workflow.role
    @project = @role.project
    # @brand = @project.brand
  end

  def set_step
    @step = @workflow.steps.find(params[:id])
  end

  def step_params
    params.require(:step).permit(:name, :description, :duration, :x_position, :y_position)
  end
end

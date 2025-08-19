ruby# app/models/role.rb
class Role < ApplicationRecord
  has_many :workflows
  has_many :steps, through: :workflows
end

# app/models/workflow.rb  
class Workflow < ApplicationRecord
  belongs_to :role
  has_many :workflow_steps
  has_many :steps, through: :workflow_steps
end

# app/models/step.rb
class Step < ApplicationRecord
  has_many :workflow_steps
  has_many :workflows, through: :workflow_steps
end
erb<!-- app/views/roles/show.html.erb -->
<script>
  const roleData = <%= @role.to_process_map_json.html_safe %>;
  loadProcessMapData(roleData);
</script>
Vuoi che sviluppi il codice Rails completo per gestire Role → Workflows → Steps? 🛤️RiprovaMPIniziamo passo passo con rails 8 tailwindcss e postgresqlModificaPerfetto! Iniziamo con Rails 8, TailwindCSS e PostgreSQL. Ti guido passo dopo passo:
🚀 Step 1: Setup Iniziale
bash# 1. Crea la nuova app Rails 8 con PostgreSQL e TailwindCSS
rails new process_mapper --database=postgresql --css=tailwind

cd process_mapper

# 2. Configura il database
# Modifica config/database.yml se necessario, poi:
rails db:create
📊 Step 2: Genera i Model
bash# Genera i model con le associazioni
rails generate model Role name:string description:text color:string
rails generate model Workflow name:string description:text color:string role:references
rails generate model Step name:string description:text duration:integer x_position:decimal y_position:decimal
rails generate model WorkflowStep workflow:references step:references order_position:integer

# Migra il database
rails db:migrate
🔧 Step 3: Setup delle Associazioni
ruby# app/models/role.rb
class Role < ApplicationRecord
  has_many :workflows, dependent: :destroy
  has_many :steps, through: :workflows
  
  validates :name, presence: true, uniqueness: true
  validates :color, presence: true
  
  def to_process_map_json
    {
      role: name,
      steps: steps.includes(:workflows).map do |step|
        {
          id: step.id,
          name: step.name,
          x: step.x_position,
          y: step.y_position,
          workflows: step.workflows.pluck(:name),
          description: step.description,
          duration: "#{step.duration} min"
        }
      end,
      workflows: workflows.includes(:steps).map do |workflow|
        {
          id: workflow.id,
          name: workflow.name,
          color: workflow.color,
          steps: workflow.workflow_steps.order(:order_position).includes(:step).map(&:step).map(&:id)
        }
      end
    }
  end
end

# app/models/workflow.rb
class Workflow < ApplicationRecord
  belongs_to :role
  has_many :workflow_steps, dependent: :destroy
  has_many :steps, through: :workflow_steps
  
  validates :name, presence: true
  validates :color, presence: true
end

# app/models/step.rb
class Step < ApplicationRecord
  has_many :workflow_steps, dependent: :destroy
  has_many :workflows, through: :workflow_steps
  
  validates :name, presence: true
  validates :x_position, :y_position, presence: true, numericality: true
end

# app/models/workflow_step.rb
class WorkflowStep < ApplicationRecord
  belongs_to :workflow
  belongs_to :step
  
  validates :order_position, presence: true, numericality: { greater_than: 0 }
  validates :workflow_id, uniqueness: { scope: :step_id }
end
🎯 Step 4: Controller e Routes
ruby# config/routes.rb
Rails.application.routes.draw do
  root 'roles#index'
  
  resources :roles do
    member do
      get :process_map
    end
    resources :workflows do
      resources :steps, except: [:show]
    end
  end
  
  resources :steps, only: [:update] # Per aggiornare posizioni via AJAX
end

# app/controllers/roles_controller.rb
class RolesController < ApplicationController
  before_action :set_role, only: [:show, :edit, :update, :destroy, :process_map]
  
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
    @role = Role.new
  end
  
  def create
    @role = Role.new(role_params)
    if @role.save
      redirect_to @role, notice: 'Ruolo creato con successo.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @role.update(role_params)
      redirect_to @role, notice: 'Ruolo aggiornato con successo.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @role.destroy
    redirect_to roles_url, notice: 'Ruolo eliminato con successo.'
  end
  
  private
  
  def set_role
    @role = Role.find(params[:id])
  end
  
  def role_params
    params.require(:role).permit(:name, :description, :color)
  end
end
🌱 Step 5: Seeds per dati di test
ruby# db/seeds.rb
# Crea ruolo Sales Manager
sales_role = Role.create!(
  name: "Sales Manager",
  description: "Gestione del processo di vendita",
  color: "#3498db"
)

# Crea workflows
lead_workflow = sales_role.workflows.create!(
  name: "Lead Management Workflow",
  description: "Gestione dei lead",
  color: "#3498db"
)

sales_workflow = sales_role.workflows.create!(
  name: "Sales Pipeline Workflow", 
  description: "Pipeline di vendita",
  color: "#e74c3c"
)

support_workflow = sales_role.workflows.create!(
  name: "Customer Support Workflow",
  description: "Supporto clienti",
  color: "#f39c12"
)

# Crea steps
steps_data = [
  { name: "Lead Capture", x: 100, y: 200, duration: 15, desc: "Raccolta dei lead" },
  { name: "Lead Qualification", x: 250, y: 200, duration: 30, desc: "Qualificazione lead" },
  { name: "First Contact", x: 400, y: 200, duration: 45, desc: "Primo contatto" },
  { name: "Needs Analysis", x: 550, y: 200, duration: 60, desc: "Analisi bisogni" },
  { name: "Proposal", x: 700, y: 200, duration: 120, desc: "Creazione proposta" },
  { name: "Closing", x: 550, y: 350, duration: 30, desc: "Chiusura vendita" },
  { name: "Onboarding", x: 400, y: 350, duration: 240, desc: "Onboarding cliente" },
  { name: "Follow-up", x: 250, y: 350, duration: 45, desc: "Follow-up post vendita" }
]

steps = steps_data.map do |step_data|
  Step.create!(
    name: step_data[:name],
    description: step_data[:desc],
    duration: step_data[:duration],
    x_position: step_data[:x],
    y_position: step_data[:y]
  )
end

# Associa steps ai workflows
lead_workflow.workflow_steps.create!([
  { step: steps[0], order_position: 1 }, # Lead Capture
  { step: steps[1], order_position: 2 }, # Lead Qualification  
  { step: steps[2], order_position: 3 }  # First Contact
])

sales_workflow.workflow_steps.create!([
  { step: steps[2], order_position: 1 }, # First Contact
  { step: steps[3], order_position: 2 }, # Needs Analysis
  { step: steps[4], order_position: 3 }, # Proposal
  { step: steps[5], order_position: 4 }  # Closing
])

support_workflow.workflow_steps.create!([
  { step: steps[5], order_position: 1 }, # Closing
  { step: steps[6], order_position: 2 }, # Onboarding
  { step: steps[7], order_position: 3 }  # Follow-up
])

puts "✅ Dati di esempio creati per Sales Manager!"
Esegui:
bash rails db:seed

-- 


🎨 Step 6: View con TailwindCSS
erb<!-- app/views/layouts/application.html.erb -->
<!DOCTYPE html>
<html>
  <head>
    <title>Process Mapper</title>
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>
    
    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
    <script src="https://d3js.org/d3.v7.min.js"></script>
  </head>

  <body class="bg-gray-50">
    <nav class="bg-white shadow-sm border-b">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between h-16">
          <div class="flex items-center">
            <%= link_to root_path, class: "text-xl font-bold text-gray-900" do %>
              🗺️ Process Mapper
            <% end %>
          </div>
          <div class="flex items-center space-x-4">
            <%= link_to "Ruoli", roles_path, class: "text-gray-700 hover:text-gray-900 px-3 py-2 rounded-md text-sm font-medium" %>
          </div>
        </div>
      </div>
    </nav>

    <main class="max-w-7xl mx-auto py-6 px-4 sm:px-6 lg:px-8">
      <% if notice %>
        <div class="bg-green-100 border border-green-400 text-green-700 px-4 py-3 rounded mb-4">
          <%= notice %>
        </div>
      <% end %>
      
      <% if alert %>
        <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4">
          <%= alert %>
        </div>
      <% end %>

      <%= yield %>
    </main>
  </body>
</html>
📋 Step 7: Index dei Ruoli
erb<!-- app/views/roles/index.html.erb -->
<div class="sm:flex sm:items-center">
  <div class="sm:flex-auto">
    <h1 class="text-2xl font-semibold text-gray-900">Ruoli Aziendali</h1>
    <p class="mt-2 text-sm text-gray-700">Lista di tutti i ruoli con i relativi process map.</p>
  </div>
  <div class="mt-4 sm:mt-0 sm:ml-16 sm:flex-none">
    <%= link_to new_role_path, class: "inline-flex items-center justify-center rounded-md border border-transparent bg-indigo-600 px-4 py-2 text-sm font-medium text-white shadow-sm hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2 sm:w-auto" do %>
      ➕ Nuovo Ruolo
    <% end %>
  </div>
</div>

<div class="mt-8 flow-root">
  <div class="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3">
    <% @roles.each do |role| %>
      <div class="bg-white overflow-hidden shadow rounded-lg">
        <div class="p-6">
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <div class="w-8 h-8 rounded-full" style="background-color: <%= role.color %>"></div>
            </div>
            <div class="ml-5 w-0 flex-1">
              <dl>
                <dt class="text-sm font-medium text-gray-500 truncate">Ruolo</dt>
                <dd class="text-lg font-medium text-gray-900"><%= role.name %></dd>
              </dl>
            </div>
          </div>
          <div class="mt-4">
            <p class="text-sm text-gray-600"><%= role.description %></p>
          </div>
          <div class="mt-4 flex justify-between">
            <span class="text-sm text-gray-500">
              <%= pluralize(role.workflows.count, 'workflow') %>
            </span>
            <span class="text-sm text-gray-500">
              <%= pluralize(role.steps.count, 'step') %>
            </span>
          </div>
        </div>
        <div class="bg-gray-50 px-6 py-3">
          <div class="flex justify-between">
            <%= link_to process_map_role_path(role), class: "text-indigo-600 hover:text-indigo-900 text-sm font-medium" do %>
              🗺️ Visualizza Process Map
            <% end %>
            <div class="flex space-x-2">
              <%= link_to edit_role_path(role), class: "text-gray-600 hover:text-gray-900" do %>
                ✏️
              <% end %>
              <%= link_to role_path(role), method: :delete, 
                    confirm: "Sei sicuro?", 
                    class: "text-red-600 hover:text-red-900" do %>
                🗑️
              <% end %>
            </div>
          </div>
        </div>
      </div>
    <% end %>
  </div>
</div>

<% if @roles.empty? %>
  <div class="text-center mt-12">
    <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
    </svg>
    <h3 class="mt-2 text-sm font-medium text-gray-900">Nessun ruolo</h3>
    <p class="mt-1 text-sm text-gray-500">Inizia creando un nuovo ruolo aziendale.</p>
    <div class="mt-6">
      <%= link_to new_role_path, class: "inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700" do %>
        ➕ Nuovo Ruolo
      <% end %>
    </div>
  </div>
<% end %>
🗺️ Step 8: Process Map View
erb<!-- app/views/roles/process_map.html.erb -->
<div class="bg-white shadow rounded-lg overflow-hidden">
  <!-- Header -->
  <div class="bg-gradient-to-r from-blue-500 via-red-500 to-yellow-500 px-6 py-8 text-center">
    <h1 class="text-3xl font-light text-white">🗺️ <%= @role.name %> Process Map</h1>
    <p class="mt-2 text-blue-100"><%= @role.description %></p>
  </div>

  <!-- Mappa -->
  <div id="process-map" class="w-full h-96 bg-white relative"></div>

  <!-- Legenda -->
  <div class="bg-gray-50 px-6 py-4">
    <div class="flex flex-wrap justify-center gap-6">
      <% @role.workflows.each do |workflow| %>
        <div class="flex items-center space-x-2">
          <div class="w-6 h-1.5 rounded-full" style="background-color: <%= workflow.color %>"></div>
          <span class="text-sm font-medium text-gray-700"><%= workflow.name %></span>
        </div>
      <% end %>
    </div>
  </div>

  <!-- Info Panel (nascosto inizialmente) -->
  <div id="step-info" class="hidden bg-blue-50 border-l-4 border-blue-400 p-4 mx-6 mb-4 rounded">
    <h4 class="text-lg font-medium text-blue-900">Informazioni Step</h4>
    <div id="step-details" class="mt-2 text-sm text-blue-700"></div>
  </div>

  <!-- Azioni -->
  <div class="bg-gray-50 px-6 py-4 border-t flex justify-between">
    <%= link_to roles_path, class: "inline-flex items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50" do %>
      ← Torna ai Ruoli
    <% end %>
    
    <div class="flex space-x-3">
      <%= link_to edit_role_path(@role), class: "inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700" do %>
        ✏️ Modifica Ruolo
      <% end %>
      
      <%= link_to role_workflows_path(@role), class: "inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-green-600 hover:bg-green-700" do %>
        🚇 Gestisci Workflows
      <% end %>
    </div>
  </div>
</div>

<!-- JavaScript per la mappa -->
<script>
  document.addEventListener('DOMContentLoaded', function() {
    const processMapData = <%= @process_map_data.to_json.html_safe %>;
    
    function getStepColor(workflows) {
      // Mappa i colori dai workflows del database
      <% color_map = @role.workflows.pluck(:name, :color).to_h %>
      const colorMap = <%= color_map.to_json.html_safe %>;
      return colorMap[workflows[0]] || "#333";
    }

    function initProcessMap() {
      const width = 1000;
      const height = 380;
      const padding = 50;

      // Pulisce il contenitore
      d3.select("#process-map").selectAll("*").remove();

      // Crea SVG
      const svg = d3.select("#process-map")
        .append("svg")
        .attr("width", "100%")
        .attr("height", "100%")
        .attr("viewBox", `0 0 ${width} ${height}`)
        .style("background", "#ffffff");

      // Gruppo principale
      const g = svg.append("g")
        .attr("transform", `translate(${padding}, ${padding})`);

      // Disegna i workflows (linee)
      processMapData.workflows.forEach(workflow => {
        const workflowSteps = workflow.steps.map(stepId => 
          processMapData.steps.find(s => s.id === stepId)
        ).filter(s => s);

        if (workflowSteps.length < 2) return;

        const lineGenerator = d3.line()
          .x(d => d.x * 0.8)
          .y(d => d.y)
          .curve(d3.curveLinear);

        g.append("path")
          .datum(workflowSteps)
          .attr("class", "workflow-line")
          .attr("d", lineGenerator)
          .style("stroke", workflow.color)
          .style("stroke-width", 8)
          .style("fill", "none")
          .style("stroke-linecap", "round");
      });

      // Disegna gli step (stazioni)
      processMapData.steps.forEach(step => {
        const isIntersection = step.workflows.length > 1;
        
        // Cerchio dello step
        g.append("circle")
          .attr("class", "step-station")
          .attr("cx", step.x * 0.8)
          .attr("cy", step.y)
          .attr("r", isIntersection ? 10 : 7)
          .style("fill", "white")
          .style("stroke", isIntersection ? "#333" : getStepColor(step.workflows))
          .style("stroke-width", 3)
          .style("cursor", "pointer")
          .on("click", function() {
            showStepInfo(step);
          })
          .on("mouseover", function() {
            d3.select(this).style("stroke-width", 5);
          })
          .on("mouseout", function() {
            d3.select(this).style("stroke-width", 3);
          });

        // Label dello step
        g.append("text")
          .attr("class", "step-label")
          .attr("x", step.x * 0.8)
          .attr("y", step.y - 15)
          .text(step.name)
          .style("font-size", "11px")
          .style("font-weight", "bold")
          .style("text-anchor", "middle")
          .style("fill", "#333")
          .style("pointer-events", "none");
      });

      console.log("Process Map caricata per ruolo:", processMapData.role);
    }

    function showStepInfo(step) {
      const infoPanel = document.getElementById("step-info");
      const stepDetails = document.getElementById("step-details");
      
      stepDetails.innerHTML = `
        <div class="grid grid-cols-1 gap-2">
          <div><strong>Step:</strong> ${step.name}</div>
          <div><strong>Workflows:</strong> ${step.workflows.join(", ")}</div>
          <div><strong>Descrizione:</strong> ${step.description}</div>
          <div><strong>Durata stimata:</strong> ${step.duration}</div>
        </div>
      `;
      
      infoPanel.classList.remove("hidden");
      infoPanel.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    }

    // Inizializza la mappa
    initProcessMap();
  });
</script>
📝 Step 9: Form per nuovo Ruolo
erb<!-- app/views/roles/new.html.erb -->
<div class="max-w-2xl mx-auto">
  <div class="mb-8">
    <h1 class="text-2xl font-semibold text-gray-900">Nuovo Ruolo</h1>
    <p class="mt-1 text-sm text-gray-600">Crea un nuovo ruolo aziendale con i suoi process map.</p>
  </div>

  <%= form_with model: @role, local: true, class: "space-y-6" do |form| %>
    <% if @role.errors.any? %>
      <div class="bg-red-50 border border-red-200 rounded-md p-4">
        <div class="flex">
          <div class="ml-3">
            <h3 class="text-sm font-medium text-red-800">
              <%= pluralize(@role.errors.count, "errore") %> impedisce il salvataggio:
            </h3>
            <div class="mt-2 text-sm text-red-700">
              <ul class="list-disc pl-5 space-y-1">
                <% @role.errors.full_messages.each do |message| %>
                  <li><%= message %></li>
                <% end %>
              </ul>
            </div>
          </div>
        </div>
      </div>
    <% end %>

    <div>
      <%= form.label :name, "Nome Ruolo", class: "block text-sm font-medium text-gray-700" %>
      <%= form.text_field :name, class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm", placeholder: "es. Sales Manager" %>
    </div>

    <div>
      <%= form.label :description, "Descrizione", class: "block text-sm font-medium text-gray-700" %>
      <%= form.text_area :description, rows: 3, class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm", placeholder: "Descrivi le responsabilità di questo ruolo..." %>
    </div>

    <div>
      <%= form.label :color, "Colore", class: "block text-sm font-medium text-gray-700" %>
      <div class="mt-1 flex items-center space-x-3">
        <%= form.color_field :color, value: (@role.color || "#3498db"), class: "h-10 w-20 rounded-md border border-gray-300" %>
        <span class="text-sm text-gray-500">Colore principale per questo ruolo</span>
      </div>
    </div>

    <div class="flex justify-end space-x-3">
      <%= link_to roles_path, class: "bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50" do %>
        Annulla
      <% end %>
      <%= form.submit "Crea Ruolo", class: "bg-indigo-600 py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white hover:bg-indigo-700" %>
    </div>
  <% end %>
</div>


🚇 Step 10: Controller Workflows
ruby# app/controllers/workflows_controller.rb
class WorkflowsController < ApplicationController
  before_action :set_role
  before_action :set_workflow, only: [:show, :edit, :update, :destroy]
  
  def index
    @workflows = @role.workflows.includes(:steps)
  end
  
  def show
    redirect_to role_workflows_path(@role)
  end
  
  def new
    @workflow = @role.workflows.build
  end
  
  def create
    @workflow = @role.workflows.build(workflow_params)
    if @workflow.save
      redirect_to role_workflows_path(@role), notice: 'Workflow creato con successo.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @workflow.update(workflow_params)
      redirect_to role_workflows_path(@role), notice: 'Workflow aggiornato con successo.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @workflow.destroy
    redirect_to role_workflows_path(@role), notice: 'Workflow eliminato con successo.'
  end
  
  private
  
  def set_role
    @role = Role.find(params[:role_id])
  end
  
  def set_workflow
    @workflow = @role.workflows.find(params[:id])
  end
  
  def workflow_params
    params.require(:workflow).permit(:name, :description, :color)
  end
end
📋 Step 11: Views Workflows
erb<!-- app/views/workflows/index.html.erb -->
<div class="mb-8">
  <nav class="flex" aria-label="Breadcrumb">
    <ol class="flex items-center space-x-4">
      <li>
        <%= link_to roles_path, class: "text-gray-400 hover:text-gray-500" do %>
          Ruoli
        <% end %>
      </li>
      <li>
        <div class="flex items-center">
          <svg class="flex-shrink-0 h-5 w-5 text-gray-300" xmlns="http://www.w3.org/2000/svg" fill="currentColor" viewBox="0 0 20 20" aria-hidden="true">
            <path d="M5.555 17.776l8-16 .894.448-8 16-.894-.448z" />
          </svg>
          <span class="ml-4 text-sm font-medium text-gray-500"><%= @role.name %></span>
        </div>
      </li>
    </ol>
  </nav>
</div>

<div class="sm:flex sm:items-center">
  <div class="sm:flex-auto">
    <h1 class="text-2xl font-semibold text-gray-900">
      🚇 Workflows - <%= @role.name %>
    </h1>
    <p class="mt-2 text-sm text-gray-700">
      Gestisci i workflow per il ruolo <%= @role.name %>.
    </p>
  </div>
  <div class="mt-4 sm:mt-0 sm:ml-16 sm:flex-none">
    <%= link_to new_role_workflow_path(@role), class: "inline-flex items-center justify-center rounded-md border border-transparent bg-indigo-600 px-4 py-2 text-sm font-medium text-white shadow-sm hover:bg-indigo-700" do %>
      ➕ Nuovo Workflow
    <% end %>
  </div>
</div>

<!-- Process Map Preview -->
<div class="mt-8 bg-white shadow rounded-lg overflow-hidden">
  <div class="px-4 py-5 sm:p-6">
    <h3 class="text-lg leading-6 font-medium text-gray-900 mb-4">
      🗺️ Anteprima Process Map
    </h3>
    <%= link_to process_map_role_path(@role), class: "inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-indigo-600 bg-indigo-100 hover:bg-indigo-200" do %>
      Visualizza Process Map Completa →
    <% end %>
  </div>
</div>

<!-- Lista Workflows -->
<div class="mt-8">
  <% if @workflows.any? %>
    <div class="bg-white shadow overflow-hidden sm:rounded-md">
      <ul class="divide-y divide-gray-200">
        <% @workflows.each do |workflow| %>
          <li>
            <div class="px-4 py-4 sm:px-6">
              <div class="flex items-center justify-between">
                <div class="flex items-center">
                  <div class="flex-shrink-0">
                    <div class="w-8 h-8 rounded-full flex items-center justify-center" 
                         style="background-color: <%= workflow.color %>">
                      <span class="text-white text-xs font-bold">🚇</span>
                    </div>
                  </div>
                  <div class="ml-4">
                    <p class="text-sm font-medium text-gray-900">
                      <%= workflow.name %>
                    </p>
                    <p class="text-sm text-gray-500">
                      <%= workflow.description %>
                    </p>
                  </div>
                </div>
                <div class="flex items-center space-x-2">
                  <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
                    <%= pluralize(workflow.steps.count, 'step') %>
                  </span>
                  <div class="flex space-x-1">
                    <%= link_to edit_role_workflow_path(@role, workflow), 
                          class: "text-indigo-600 hover:text-indigo-900 p-1" do %>
                      ✏️
                    <% end %>
                    <%= link_to role_workflow_path(@role, workflow), 
                          method: :delete,
                          confirm: "Eliminare il workflow '#{workflow.name}'?",
                          class: "text-red-600 hover:text-red-900 p-1" do %>
                      🗑️
                    <% end %>
                    <%= link_to role_workflow_steps_path(@role, workflow), 
                          class: "text-green-600 hover:text-green-900 p-1" do %>
                      📍 Steps
                    <% end %>
                  </div>
                </div>
              </div>
              
              <!-- Mini preview degli step -->
              <% if workflow.steps.any? %>
                <div class="mt-3 ml-12">
                  <div class="flex flex-wrap gap-2">
                    <% workflow.workflow_steps.order(:order_position).includes(:step).each do |ws| %>
                      <span class="inline-flex items-center px-2 py-1 rounded text-xs font-medium bg-gray-50 text-gray-700 border">
                        <%= ws.order_position %>. <%= ws.step.name %>
                      </span>
                    <% end %>
                  </div>
                </div>
              <% else %>
                <div class="mt-3 ml-12">
                  <p class="text-sm text-gray-400 italic">Nessun step configurato</p>
                </div>
              <% end %>
            </div>
          </li>
        <% end %>
      </ul>
    </div>
  <% else %>
    <!-- Empty State -->
    <div class="text-center py-12">
      <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 20l-5.447-2.724A1 1 0 013 16.382V5.618a1 1 0 011.447-.894L9 7m0 13l6-3m-6 3V7m6 10l4.553 2.276A1 1 0 0021 18.382V7.618a1 1 0 00-1.447-.894L15 4m0 13V4m0 0L9 7" />
      </svg>
      <h3 class="mt-2 text-sm font-medium text-gray-900">Nessun workflow</h3>
      <p class="mt-1 text-sm text-gray-500">
        Inizia creando il primo workflow per <%= @role.name %>.
      </p>
      <div class="mt-6">
        <%= link_to new_role_workflow_path(@role), 
              class: "inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700" do %>
          🚇 Crea Primo Workflow
        <% end %>
      </div>
    </div>
  <% end %>
</div>

<!-- Azioni Footer -->
<div class="mt-8 flex justify-between">
  <%= link_to roles_path, 
        class: "inline-flex items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50" do %>
    ← Torna ai Ruoli
  <% end %>
  
  <%= link_to process_map_role_path(@role), 
        class: "inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-green-600 hover:bg-green-700" do %>
    🗺️ Visualizza Process Map
  <% end %>
</div>
📝 Step 12: Form Workflows
erb<!-- app/views/workflows/new.html.erb -->
<div class="max-w-2xl mx-auto">
  <!-- Breadcrumb -->
  <nav class="flex mb-8" aria-label="Breadcrumb">
    <ol class="flex items-center space-x-4">
      <li><%= link_to "Ruoli", roles_path, class: "text-gray-400 hover:text-gray-500" %></li>
      <li><%= link_to @role.name, role_workflows_path(@role), class: "text-gray-400 hover:text-gray-500" %></li>
      <li class="text-gray-500">Nuovo Workflow</li>
    </ol>
  </nav>

  <div class="mb-8">
    <h1 class="text-2xl font-semibold text-gray-900">
      Nuovo Workflow per <%= @role.name %>
    </h1>
    <p class="mt-1 text-sm text-gray-600">
      Crea un nuovo workflow che rappresenterà una linea nel process map.
    </p>
  </div>

  <%= form_with model: [@role, @workflow], local: true, class: "space-y-6" do |form| %>
    <% if @workflow.errors.any? %>
      <div class="bg-red-50 border border-red-200 rounded-md p-4">
        <div class="flex">
          <div class="ml-3">
            <h3 class="text-sm font-medium text-red-800">
              <%= pluralize(@workflow.errors.count, "errore") %> impedisce il salvataggio:
            </h3>
            <div class="mt-2 text-sm text-red-700">
              <ul class="list-disc pl-5 space-y-1">
                <% @workflow.errors.full_messages.each do |message| %>
                  <li><%= message %></li>
                <% end %>
              </ul>
            </div>
          </div>
        </div>
      </div>
    <% end %>

    <div>
      <%= form.label :name, "Nome Workflow", class: "block text-sm font-medium text-gray-700" %>
      <%= form.text_field :name, 
            class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm", 
            placeholder: "es. Lead Management Workflow" %>
      <p class="mt-1 text-sm text-gray-500">
        Il nome del processo che questo workflow rappresenta
      </p>
    </div>

    <div>
      <%= form.label :description, "Descrizione", class: "block text-sm font-medium text-gray-700" %>
      <%= form.text_area :description, 
            rows: 3, 
            class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm", 
            placeholder: "Descrivi il processo e i suoi obiettivi..." %>
    </div>

    <div>
      <%= form.label :color, "Colore Linea", class: "block text-sm font-medium text-gray-700" %>
      <div class="mt-1 flex items-center space-x-4">
        <%= form.color_field :color, 
              value: (@workflow.color || "#3498db"), 
              class: "h-10 w-20 rounded-md border border-gray-300" %>
        
        <!-- Colori predefiniti -->
        <div class="flex space-x-2">
          <% %w[#3498db #e74c3c #f39c12 #2ecc71 #9b59b6 #34495e].each do |color| %>
            <button type="button" 
                    onclick="document.getElementById('workflow_color').value='<%= color %>'"
                    class="w-8 h-8 rounded-full border border-gray-300 hover:border-gray-400"
                    style="background-color: <%= color %>">
            </button>
          <% end %>
        </div>
      </div>
      <p class="mt-1 text-sm text-gray-500">
        Colore che rappresenterà questo workflow nella mappa
      </p>
    </div>

    <!-- Preview -->
    <div class="bg-gray-50 p-4 rounded-lg">
      <h4 class="text-sm font-medium text-gray-900 mb-2">Anteprima</h4>
      <div class="flex items-center space-x-3">
        <div id="color-preview" class="w-8 h-2 rounded-full bg-blue-500"></div>
        <span class="text-sm text-gray-700">Così apparirà nella mappa del processo</span>
      </div>
    </div>

    <div class="flex justify-end space-x-3">
      <%= link_to role_workflows_path(@role), 
            class: "bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50" do %>
        Annulla
      <% end %>
      <%= form.submit "Crea Workflow", 
            class: "bg-indigo-600 py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white hover:bg-indigo-700" %>
    </div>
  <% end %>
</div>

<script>
  // Preview del colore in tempo reale
  document.addEventListener('DOMContentLoaded', function() {
    const colorInput = document.getElementById('workflow_color');
    const colorPreview = document.getElementById('color-preview');
    
    function updatePreview() {
      colorPreview.style.backgroundColor = colorInput.value;
    }
    
    colorInput.addEventListener('input', updatePreview);
    updatePreview(); // Inizializza
  });
</script>
erb<!-- app/views/workflows/edit.html.erb -->
<div class="max-w-2xl mx-auto">
  <!-- Breadcrumb -->
  <nav class="flex mb-8" aria-label="Breadcrumb">
    <ol class="flex items-center space-x-4">
      <li><%= link_to "Ruoli", roles_path, class: "text-gray-400 hover:text-gray-500" %></li>
      <li><%= link_to @role.name, role_workflows_path(@role), class: "text-gray-400 hover:text-gray-500" %></li>
      <li class="text-gray-500">Modifica <%= @workflow.name %></li>
    </ol>
  </nav>

  <div class="mb-8">
    <h1 class="text-2xl font-semibold text-gray-900">
      Modifica Workflow: <%= @workflow.name %>
    </h1>
    <p class="mt-1 text-sm text-gray-600">
      Aggiorna le informazioni del workflow.
    </p>
  </div>

  <%= form_with model: [@role, @workflow], local: true, class: "space-y-6" do |form| %>
    <% if @workflow.errors.any? %>
      <div class="bg-red-50 border border-red-200 rounded-md p-4">
        <div class="flex">
          <div class="ml-3">
            <h3 class="text-sm font-medium text-red-800">
              <%= pluralize(@workflow.errors.count, "errore") %> impedisce il salvataggio:
            </h3>
            <div class="mt-2 text-sm text-red-700">
              <ul class="list-disc pl-5 space-y-1">
                <% @workflow.errors.full_messages.each do |message| %>
                  <li><%= message %></li>
                <% end %>
              </ul>
            </div>
          </div>
        </div>
      </div>
    <% end %>

    <div>
      <%= form.label :name, "Nome Workflow", class: "block text-sm font-medium text-gray-700" %>
      <%= form.text_field :name, 
            class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm" %>
    </div>

    <div>
      <%= form.label :description, "Descrizione", class: "block text-sm font-medium text-gray-700" %>
      <%= form.text_area :description, 
            rows: 3, 
            class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm" %>
    </div>

    <div>
      <%= form.label :color, "Colore Linea", class: "block text-sm font-medium text-gray-700" %>
      <div class="mt-1 flex items-center space-x-4">
        <%= form.color_field :color, 
              class: "h-10 w-20 rounded-md border border-gray-300" %>
        
        <!-- Colori predefiniti -->
        <div class="flex space-x-2">
          <% %w[#3498db #e74c3c #f39c12 #2ecc71 #9b59b6 #34495e].each do |color| %>
            <button type="button" 
                    onclick="document.getElementById('workflow_color').value='<%= color %>'"
                    class="w-8 h-8 rounded-full border border-gray-300 hover:border-gray-400"
                    style="background-color: <%= color %>">
            </button>
          <% end %>
        </div>
      </div>
    </div>

    <!-- Stats workflow -->
    <div class="bg-blue-50 p-4 rounded-lg">
      <h4 class="text-sm font-medium text-blue-900 mb-2">Statistiche Workflow</h4>
      <div class="grid grid-cols-2 gap-4 text-sm">
        <div>
          <span class="text-blue-700">Steps configurati:</span>
          <span class="font-medium"><%= @workflow.steps.count %></span>
        </div>
        <div>
          <span class="text-blue-700">Durata totale stimata:</span>
          <span class="font-medium"><%= @workflow.steps.sum(:duration) %> min</span>
        </div>
      </div>
    </div>

    <div class="flex justify-end space-x-3">
      <%= link_to role_workflows_path(@role), 
            class: "bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50" do %>
        Annulla
      <% end %>
      <%= form.submit "Aggiorna Workflow", 
            class: "bg-indigo-600 py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white hover:bg-indigo-700" %>
    </div>
  <% end %>
</div>
Perfetto! Aggiungiamo la gestione degli Steps:
📍 Step 13: Controller Steps
ruby# app/controllers/steps_controller.rb
class StepsController < ApplicationController
  before_action :set_role_and_workflow, except: [:update]
  before_action :set_step, only: [:edit, :update, :destroy]
  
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
                  notice: 'Step creato e aggiunto al workflow con successo.'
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
                    notice: 'Step aggiornato con successo.'
      else
        render :edit, status: :unprocessable_entity
      end
    else
      # Update posizione via AJAX
      if @step.update(position_params)
        render json: { status: 'success' }
      else
        render json: { status: 'error', errors: @step.errors }
      end
    end
  end
  
  def destroy
    workflow_step = @workflow.workflow_steps.find_by(step: @step)
    workflow_step&.destroy
    
    # Se lo step non è usato in altri workflow, lo elimina completamente
    if @step.workflow_steps.count == 0
      @step.destroy
      message = 'Step eliminato completamente (non utilizzato in altri workflow).'
    else
      message = 'Step rimosso dal workflow (ancora utilizzato in altri workflow).'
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
    
    render json: { status: 'success' }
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
🔄 Step 14: Aggiorna Routes
ruby# config/routes.rb
Rails.application.routes.draw do
  root 'roles#index'
  
  resources :roles do
    member do
      get :process_map
    end
    resources :workflows do
      resources :steps, except: [:show] do
        member do
          post :add_existing
        end
        collection do
          post :reorder
        end
      end
    end
  end
  
  # Route per aggiornare posizioni step via AJAX
  resources :steps, only: [:update]
end
📋 Step 15: Views Steps
erb<!-- app/views/steps/index.html.erb -->
<div class="mb-8">
  <nav class="flex" aria-label="Breadcrumb">
    <ol class="flex items-center space-x-4">
      <li><%= link_to "Ruoli", roles_path, class: "text-gray-400 hover:text-gray-500" %></li>
      <li><%= link_to @role.name, role_workflows_path(@role), class: "text-gray-400 hover:text-gray-500" %></li>
      <li><span class="text-gray-500"><%= @workflow.name %></span></li>
    </ol>
  </nav>
</div>

<div class="sm:flex sm:items-center">
  <div class="sm:flex-auto">
    <h1 class="text-2xl font-semibold text-gray-900">
      📍 Steps - <%= @workflow.name %>
    </h1>
    <p class="mt-2 text-sm text-gray-700">
      Gestisci gli step (stazioni) del workflow. Puoi creare nuovi step o aggiungere step esistenti.
    </p>
  </div>
  <div class="mt-4 sm:mt-0 sm:ml-16 sm:flex-none space-x-3">
    <%= link_to new_role_workflow_step_path(@role, @workflow), 
          class: "inline-flex items-center justify-center rounded-md border border-transparent bg-indigo-600 px-4 py-2 text-sm font-medium text-white shadow-sm hover:bg-indigo-700" do %>
      ➕ Nuovo Step
    <% end %>
  </div>
</div>

<!-- Info Workflow -->
<div class="mt-6 bg-white shadow rounded-lg p-6">
  <div class="flex items-center space-x-4">
    <div class="w-12 h-12 rounded-full flex items-center justify-center" 
         style="background-color: <%= @workflow.color %>">
      <span class="text-white font-bold">🚇</span>
    </div>
    <div>
      <h3 class="text-lg font-medium text-gray-900"><%= @workflow.name %></h3>
      <p class="text-sm text-gray-500"><%= @workflow.description %></p>
    </div>
    <div class="flex-1"></div>
    <div class="text-right">
      <div class="text-sm text-gray-500">Steps configurati</div>
      <div class="text-2xl font-bold text-gray-900"><%= @workflow_steps.count %></div>
    </div>
  </div>
</div>

<!-- Steps del Workflow (Ordinabili) -->
<div class="mt-8">
  <h3 class="text-lg font-medium text-gray-900 mb-4">Steps nel Workflow</h3>
  
  <% if @workflow_steps.any? %>
    <div id="workflow-steps" class="bg-white shadow overflow-hidden sm:rounded-md">
      <ul class="divide-y divide-gray-200" id="sortable-steps">
        <% @workflow_steps.each do |workflow_step| %>
          <li class="step-item" data-step-id="<%= workflow_step.step.id %>">
            <div class="px-4 py-4 sm:px-6">
              <div class="flex items-center justify-between">
                <div class="flex items-center space-x-4">
                  <!-- Drag Handle -->
                  <div class="drag-handle cursor-move text-gray-400 hover:text-gray-600">
                    ⋮⋮
                  </div>
                  
                  <!-- Order Position -->
                  <div class="flex-shrink-0">
                    <span class="inline-flex items-center justify-center w-8 h-8 rounded-full bg-indigo-100 text-indigo-800 text-sm font-medium">
                      <%= workflow_step.order_position %>
                    </span>
                  </div>
                  
                  <!-- Step Info -->
                  <div class="min-w-0 flex-1">
                    <p class="text-sm font-medium text-gray-900">
                      <%= workflow_step.step.name %>
                    </p>
                    <p class="text-sm text-gray-500">
                      <%= workflow_step.step.description %>
                    </p>
                    <div class="mt-1 flex items-center space-x-4 text-xs text-gray-400">
                      <span>⏱️ <%= workflow_step.step.duration %> min</span>
                      <span>📍 (<%= workflow_step.step.x_position %>, <%= workflow_step.step.y_position %>)</span>
                      <% if workflow_step.step.workflows.count > 1 %>
                        <span class="text-amber-600">🔄 Condiviso (<%= workflow_step.step.workflows.count %> workflows)</span>
                      <% end %>
                    </div>
                  </div>
                </div>
                
                <!-- Actions -->
                <div class="flex items-center space-x-2">
                  <%= link_to edit_role_workflow_step_path(@role, @workflow, workflow_step.step), 
                        class: "text-indigo-600 hover:text-indigo-900 p-1" do %>
                    ✏️
                  <% end %>
                  <%= link_to role_workflow_step_path(@role, @workflow, workflow_step.step), 
                        method: :delete,
                        confirm: "Rimuovere '#{workflow_step.step.name}' da questo workflow?",
                        class: "text-red-600 hover:text-red-900 p-1" do %>
                    🗑️
                  <% end %>
                </div>
              </div>
            </div>
          </li>
        <% end %>
      </ul>
    </div>
    
    <!-- Stats -->
    <div class="mt-4 bg-gray-50 rounded-lg p-4">
      <div class="grid grid-cols-3 gap-4 text-center">
        <div>
          <div class="text-2xl font-bold text-gray-900"><%= @workflow_steps.count %></div>
          <div class="text-sm text-gray-500">Total Steps</div>
        </div>
        <div>
          <div class="text-2xl font-bold text-gray-900"><%= @workflow.steps.sum(:duration) %></div>
          <div class="text-sm text-gray-500">Minuti Totali</div>
        </div>
        <div>
          <div class="text-2xl font-bold text-gray-900">
            <%= @workflow.steps.joins(:workflow_steps).where(workflow_steps: { workflow_id: @workflow.id }).distinct.joins(:workflows).where.not(workflows: { id: @workflow.id }).count %>
          </div>
          <div class="text-sm text-gray-500">Steps Condivisi</div>
        </div>
      </div>
    </div>
  <% else %>
    <!-- Empty State -->
    <div class="text-center py-12 bg-white rounded-lg shadow">
      <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
      </svg>
      <h3 class="mt-2 text-sm font-medium text-gray-900">Nessun step</h3>
      <p class="mt-1 text-sm text-gray-500">
        Inizia aggiungendo il primo step a questo workflow.
      </p>
      <div class="mt-6">
        <%= link_to new_role_workflow_step_path(@role, @workflow), 
              class: "inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-indigo-600 hover:bg-indigo-700" do %>
          📍 Crea Primo Step
        <% end %>
      </div>
    </div>
  <% end %>
</div>

<!-- Steps Disponibili per Aggiunta -->
<% if @available_steps.any? %>
  <div class="mt-8">
    <h3 class="text-lg font-medium text-gray-900 mb-4">Steps Disponibili</h3>
    <p class="text-sm text-gray-600 mb-4">
      Questi step esistono già e possono essere aggiunti a questo workflow:
    </p>
    
    <div class="bg-white shadow overflow-hidden sm:rounded-md">
      <ul class="divide-y divide-gray-200">
        <% @available_steps.each do |step| %>
          <li>
            <div class="px-4 py-4 sm:px-6">
              <div class="flex items-center justify-between">
                <div class="flex items-center space-x-4">
                  <div class="flex-shrink-0">
                    <div class="w-8 h-8 rounded-full bg-gray-100 flex items-center justify-center">
                      <span class="text-gray-600 text-xs">📍</span>
                    </div>
                  </div>
                  <div>
                    <p class="text-sm font-medium text-gray-900"><%= step.name %></p>
                    <p class="text-sm text-gray-500"><%= step.description %></p>
                    <div class="mt-1 text-xs text-gray-400">
                      ⏱️ <%= step.duration %> min • 📍 (<%= step.x_position %>, <%= step.y_position %>)
                    </div>
                  </div>
                </div>
                <%= link_to add_existing_role_workflow_step_path(@role, @workflow, step_id: step.id), 
                      method: :post,
                      class: "inline-flex items-center px-3 py-1 border border-transparent text-xs font-medium rounded text-indigo-700 bg-indigo-100 hover:bg-indigo-200" do %>
                  ➕ Aggiungi
                <% end %>
              </div>
            </div>
          </li>
        <% end %>
      </ul>
    </div>
  </div>
<% end %>

<!-- Actions Footer -->
<div class="mt-8 flex justify-between">
  <%= link_to role_workflows_path(@role), 
        class: "inline-flex items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50" do %>
    ← Torna ai Workflows
  <% end %>
  
  <div class="flex space-x-3">
    <%= link_to process_map_role_path(@role), 
          class: "inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-green-600 hover:bg-green-700" do %>
      🗺️ Visualizza Process Map
    <% end %>
  </div>
</div>

<!-- JavaScript per Drag & Drop -->
<script src="https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js"></script>
<script>
  document.addEventListener('DOMContentLoaded', function() {
    const sortableList = document.getElementById('sortable-steps');
    
    if (sortableList) {
      Sortable.create(sortableList, {
        handle: '.drag-handle',
        animation: 150,
        onEnd: function(evt) {
          const stepIds = Array.from(sortableList.children).map(item => 
            item.getAttribute('data-step-id')
          );
          
          // Aggiorna i numeri di posizione visivamente
          sortableList.children.forEach((item, index) => {
            const badge = item.querySelector('.rounded-full');
            if (badge) badge.textContent = index + 1;
          });
          
          // Salva il nuovo ordine sul server
          fetch('<%= reorder_role_workflow_steps_path(@role, @workflow) %>', {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
            },
            body: JSON.stringify({ step_ids: stepIds })
          });
        }
      });
    }
  });
</script>
📝 Step 16: Form Steps
erb<!-- app/views/steps/new.html.erb -->
<div class="max-w-2xl mx-auto">
  <!-- Breadcrumb -->
  <nav class="flex mb-8" aria-label="Breadcrumb">
    <ol class="flex items-center space-x-4">
      <li><%= link_to "Ruoli", roles_path, class: "text-gray-400 hover:text-gray-500" %></li>
      <li><%= link_to @role.name, role_workflows_path(@role), class: "text-gray-400 hover:text-gray-500" %></li>
      <li><%= link_to @workflow.name, role_workflow_steps_path(@role, @workflow), class: "text-gray-400 hover:text-gray-500" %></li>
      <li class="text-gray-500">Nuovo Step</li>
    </ol>
  </nav>

  <div class="mb-8">
    <h1 class="text-2xl font-semibold text-gray-900">
      Nuovo Step per <%= @workflow.name %>
    </h1>
    <p class="mt-1 text-sm text-gray-600">
      Crea un nuovo step che rappresenterà una stazione nel process map.
    </p>
  </div>

  <%= form_with model: [@role, @workflow, @step], local: true, class: "space-y-6" do |form| %>
    <% if @step.errors.any? %>
      <div class="bg-red-50 border border-red-200 rounded-md p-4">
        <div class="flex">
          <div class="ml-3">
            <h3 class="text-sm font-medium text-red-800">
              <%= pluralize(@step.errors.count, "errore") %> impedisce il salvataggio:
            </h3>
            <div class="mt-2 text-sm text-red-700">
              <ul class="list-disc pl-5 space-y-1">
                <% @step.errors.full_messages.each do |message| %>
                  <li><%= message %></li>
                <% end %>
              </ul>
            </div>
          </div>
        </div>
      </div>
    <% end %>

    <div class="grid grid-cols-1 gap-6 sm:grid-cols-2">
      <div class="sm:col-span-2">
        <%= form.label :name, "Nome Step", class: "block text-sm font-medium text-gray-700" %>
        <%= form.text_field :name, 
              class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm", 
              placeholder: "es. Lead Qualification" %>
      </div>

      <div class="sm:col-span-2">
        <%= form.label :description, "Descrizione", class: "block text-sm font-medium text-gray-700" %>
        <%= form.text_area :description, 
              rows: 3, 
              class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm", 
              placeholder: "Descrivi cosa succede in questo step..." %>
      </div>

      <div>
        <%= form.label :duration, "Durata (minuti)", class: "block text-sm font-medium text-gray-700" %>
        <%= form.number_field :duration, 
              class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm", 
              placeholder: "30", min: 1 %>
      </div>

      <div>
        <!-- Placeholder per statistiche -->
        <div class="text-sm text-gray-500">
          <p><strong>Posizione nella mappa:</strong></p>
          <p class="text-xs">Sarà determinata automaticamente</p>
        </div>
      </div>
    </div>

    <!-- Posizione Mappa -->
    <div class="bg-gray-50 p-4 rounded-lg">
      <h4 class="text-sm font-medium text-gray-900 mb-3">Posizione nella Mappa</h4>
      <div class="grid grid-cols-2 gap-4">
        <div>
          <%= form.label :x_position, "Posizione X", class: "block text-sm font-medium text-gray-700" %>
          <%= form.number_field :x_position, 
                step: 0.1,
                value: (@step.x_position || ((@workflow.steps.maximum(:x_position) || 0) + 150)),
                class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm" %>
        </div>
        <div>
          <%= form.label :y_position, "Posizione Y", class: "block text-sm font-medium text-gray-700" %>
          <%= form.number_field :y_position, 
                step: 0.1,
                value: (@step.y_position || 200),
                class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm" %>
        </div>
      </div>
      <p class="mt-2 text-xs text-gray-500">
        Coordinate per posizionare lo step nella mappa del processo. Valori tipici: X(0-1000), Y(0-400)
      </p>
    </div>

    <!-- Preview -->
    <div class="bg-blue-50 p-4 rounded-lg">
      <h4 class="text-sm font-medium text-blue-900 mb-2">Anteprima</h4>
      <div class="flex items-center space-x-3">
        <div class="w-3 h-3 rounded-full border-2 border-blue-600 bg-white"></div>
        <span class="text-sm text-blue-700">Così apparirà come stazione nella mappa</span>
      </div>
    </div>

    <div class="flex justify-end space-x-3">
      <%= link_to role_workflow_steps_path(@role, @workflow), 
            class: "bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50" do %>
        Annulla
      <% end %>
      <%= form.submit "Crea Step", 
            class: "bg-indigo-600 py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white hover:bg-indigo-700" %>
    </div>
  <% end %>
</div>
erb<!-- app/views/steps/edit.html.erb -->
<div class="max-w-2xl mx-auto">
  <!-- Breadcrumb -->
  <nav class="flex mb-8" aria-label="Breadcrumb">
    <ol class="flex items-center space-x-4">
      <li><%= link_to "Ruoli", roles_path, class: "text-gray-400 hover:text-gray-500" %></li>
      <li><%= link_to @role.name, role_workflows_path(@role), class: "text-gray-400 hover:text-gray-500" %></li>
      <li><%= link_to @workflow.name, role_workflow_steps_path(@role, @workflow), class: "text-gray-400 hover:text-gray-500" %></li>
      <li class="text-gray-500">Modifica <%= @step.name %></li>
    </ol>
  </nav>

  <div class="mb-8">
    <h1 class="text-2xl font-semibold text-gray-900">
      Modifica Step: <%= @step.name %>
    </h1>
    <p class="mt-1 text-sm text-gray-600">
      Aggiorna le informazioni dello step.
    </p>
  </div>

  <%= form_with model: [@role, @workflow, @step], local: true, class: "space-y-6" do |form| %>
    <% if @step.errors.any? %>
      <div class="bg-red-50 border border-red-200 rounded-md p-4">
        <div class="flex">
          <div class="ml-3">
            <h3 class="text-sm font-medium text-red-800">
              <%= pluralize(@step.errors.count, "errore") %> impedisce il salvataggio:
            </h3>
            <div class="mt-2 text-sm text-red-700">
              <ul class="list-disc pl-5 space-y-1">
                <% @step.errors.full_messages.each do |message| %>
                  <li><%= message %></li>
                <% end %>
              </ul>
            </div>
          </div>
        </div>
      </div>
    <% end %>

    <div class="grid grid-cols-1 gap-6 sm:grid-cols-2">
      <div class="sm:col-span-2">
        <%= form.label :name, "Nome Step", class: "block text-sm font-medium text-gray-700" %>
        <%= form.text_field :name, 
              class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm" %>
      </div>

      <div class="sm:col-span-2">
        <%= form.label :description, "Descrizione", class: "block text-sm font-medium text-gray-700" %>
        <%= form.text_area :description, 
              rows: 3, 
              class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm" %>
      </div>

      <div>
        <%= form.label :duration, "Durata (minuti)", class: "block text-sm font-medium text-gray-700" %>
        <%= form.number_field :duration, 
              class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm", 
              min: 1 %>
      </div>

      <div>
        <!-- Statistiche utilizzo -->
        <div class="text-sm text-gray-500">
          <p><strong>Utilizzo:</strong></p>
          <p class="text-xs">Utilizzato in <%= @step.workflows.count %> workflow(s)</p>
          <% if @step.workflows.count > 1 %>
            <p class="text-xs text-amber-600">⚠️ Step condiviso - le modifiche influenzeranno tutti i workflow</p>
          <% end %>
        </div>
      </div>
    </div>

    <!-- Posizione Mappa -->
    <div class="bg-gray-50 p-4 rounded-lg">
      <h4 class="text-sm font-medium text-gray-900 mb-3">Posizione nella Mappa</h4>
      <div class="grid grid-cols-2 gap-4">
        <div>
          <%= form.label :x_position, "Posizione X", class: "block text-sm font-medium text-gray-700" %>
          <%= form.number_field :x_position, 
                step: 0.1,
                class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm" %>
        </div>
        <div>
          <%= form.label :y_position, "Posizione Y", class: "block text-sm font-medium text-gray-700" %>
          <%= form.number_field :y_position, 
                step: 0.1,
                class: "mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm" %>
        </div>
      </div>
    </div>

    <!-- Workflow che usano questo step -->
    <% if @step.workflows.count > 1 %>
      <div class="bg-amber-50 p-4 rounded-lg">
        <h4 class="text-sm font-medium text-amber-900 mb-2">Workflows che utilizzano questo step:</h4>
        <div class="space-y-1">
          <% @step.workflows.each do |workflow| %>
            <div class="flex items-center space-x-2">
              <div class="w-3 h-1 rounded-full" style="background-color: <%= workflow.color %>"></div>
              <span class="text-sm text-amber-700"><%= workflow.role.name %> → <%= workflow.name %></span>
            </div>
          <% end %>
        </div>
      </div>
    <% end %>

    <div class="flex justifyMPContinuaerb   <div class="flex justify-end space-x-3">
     <%= link_to role_workflow_steps_path(@role, @workflow), 
           class: "bg-white py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 hover:bg-gray-50" do %>
       Annulla
     <% end %>
     <%= form.submit "Aggiorna Step", 
           class: "bg-indigo-600 py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white hover:bg-indigo-700" %>
   </div>
 <% end %>
</div>
📊 Step 17: Aggiorna Model per migliore JSON
ruby# app/models/role.rb (aggiorna il metodo to_process_map_json)
class Role < ApplicationRecord
  has_many :workflows, dependent: :destroy
  has_many :steps, through: :workflows
  
  validates :name, presence: true, uniqueness: true
  validates :color, presence: true
  
  def to_process_map_json
    {
      role: name,
      steps: steps.includes(workflows: :role).distinct.map do |step|
        {
          id: step.id,
          name: step.name,
          x: step.x_position,
          y: step.y_position,
          workflows: step.workflows.where(role: self).pluck(:name),
          description: step.description,
          duration: "#{step.duration} min"
        }
      end,
      workflows: workflows.includes(workflow_steps: :step).map do |workflow|
        {
          id: workflow.id,
          name: workflow.name,
          color: workflow.color,
          steps: workflow.workflow_steps.order(:order_position).map(&:step_id)
        }
      end
    }
  end
end
🌱 Step 18: Aggiorna Seeds con più dati
ruby# db/seeds.rb (aggiorna per avere più dati realistici)
# Elimina dati esistenti
Role.destroy_all

# Crea ruolo Sales Manager
sales_role = Role.create!(
  name: "Sales Manager",
  description: "Gestione completa del processo di vendita",
  color: "#2563eb"
)

# Crea workflows
lead_workflow = sales_role.workflows.create!(
  name: "Lead Management",
  description: "Gestione e qualificazione dei lead",
  color: "#3b82f6"
)

sales_workflow = sales_role.workflows.create!(
  name: "Sales Pipeline", 
  description: "Pipeline di vendita dal contatto alla chiusura",
  color: "#ef4444"
)

support_workflow = sales_role.workflows.create!(
  name: "Customer Success",
  description: "Supporto e crescita del cliente",
  color: "#f59e0b"
)

# Crea steps con posizioni più realistiche
steps = []

# Lead Management Steps
steps << Step.create!(name: "Lead Capture", description: "Raccolta lead da website, eventi, referral", duration: 10, x_position: 100, y_position: 200)
steps << Step.create!(name: "Lead Scoring", description: "Valutazione automatica del lead", duration: 5, x_position: 200, y_position: 200)
steps << Step.create!(name: "Lead Qualification", description: "Qualificazione manuale BANT", duration: 30, x_position: 300, y_position: 200)
steps << Step.create!(name: "Lead Assignment", description: "Assegnazione al sales rep appropriato", duration: 5, x_position: 400, y_position: 200)

# Sales Pipeline Steps
steps << Step.create!(name: "Discovery Call", description: "Prima chiamata di scoperta bisogni", duration: 45, x_position: 500, y_position: 200)
steps << Step.create!(name: "Needs Analysis", description: "Analisi approfondita delle necessità", duration: 60, x_position: 600, y_position: 200)
steps << Step.create!(name: "Demo/Proposal", description: "Presentazione demo e proposta commerciale", duration: 90, x_position: 700, y_position: 200)
steps << Step.create!(name: "Negotiation", description: "Negoziazione termini e condizioni", duration: 120, x_position: 800, y_position: 200)
steps << Step.create!(name: "Contract Signing", description: "Firma del contratto", duration: 30, x_position: 700, y_position: 350)

# Customer Success Steps  
steps << Step.create!(name: "Onboarding", description: "Processo di onboarding del cliente", duration: 180, x_position: 600, y_position: 350)
steps << Step.create!(name: "Training", description: "Formazione del team cliente", duration: 240, x_position: 500, y_position: 350)
steps << Step.create!(name: "Go-Live Support", description: "Supporto durante il go-live", duration: 120, x_position: 400, y_position: 350)
steps << Step.create!(name: "Health Check", description: "Verifica periodica dello stato cliente", duration: 60, x_position: 300, y_position: 350)
steps << Step.create!(name: "Upselling Review", description: "Revisione opportunità di upselling", duration: 90, x_position: 200, y_position: 350)

# Workflow → Steps associations
# Lead Management: 0-3
lead_workflow.workflow_steps.create!([
  { step: steps[0], order_position: 1 },  # Lead Capture
  { step: steps[1], order_position: 2 },  # Lead Scoring
  { step: steps[2], order_position: 3 },  # Lead Qualification
  { step: steps[3], order_position: 4 }   # Lead Assignment
])

# Sales Pipeline: 3,4,5,6,7,8 (condivide Lead Assignment)
sales_workflow.workflow_steps.create!([
  { step: steps[3], order_position: 1 },  # Lead Assignment (condiviso)
  { step: steps[4], order_position: 2 },  # Discovery Call
  { step: steps[5], order_position: 3 },  # Needs Analysis
  { step: steps[6], order_position: 4 },  # Demo/Proposal
  { step: steps[7], order_position: 5 },  # Negotiation
  { step: steps[8], order_position: 6 }   # Contract Signing
])

# Customer Success: 8,9,10,11,12,13 (condivide Contract Signing)
support_workflow.workflow_steps.create!([
  { step: steps[8], order_position: 1 },  # Contract Signing (condiviso)
  { step: steps[9], order_position: 2 },  # Onboarding
  { step: steps[10], order_position: 3 }, # Training
  { step: steps[11], order_position: 4 }, # Go-Live Support
  { step: steps[12], order_position: 5 }, # Health Check
  { step: steps[13], order_position: 6 }  # Upselling Review
])

# Crea secondo ruolo per test
hr_role = Role.create!(
  name: "HR Manager",
  description: "Gestione risorse umane e recruiting",
  color: "#059669"
)

recruiting_workflow = hr_role.workflows.create!(
  name: "Recruiting Process",
  description: "Processo di selezione e assunzione",
  color: "#10b981"
)

# HR Steps
hr_steps = []
hr_steps << Step.create!(name: "Job Posting", description: "Pubblicazione offerta di lavoro", duration: 30, x_position: 100, y_position: 200)
hr_steps << Step.create!(name: "CV Screening", description: "Screening iniziale dei CV", duration: 15, x_position: 200, y_position: 200)
hr_steps << Step.create!(name: "Phone Interview", description: "Intervista telefonica preliminare", duration: 30, x_position: 300, y_position: 200)
hr_steps << Step.create!(name: "Technical Interview", description: "Intervista tecnica", duration: 90, x_position: 400, y_position: 200)
hr_steps << Step.create!(name: "Final Interview", description: "Intervista finale con manager", duration: 60, x_position: 500, y_position: 200)
hr_steps << Step.create!(name: "Offer", description: "Preparazione e invio offerta", duration: 45, x_position: 600, y_position: 200)
hr_steps << Step.create!(name: "Contract", description: "Preparazione contratto", duration: 60, x_position: 700, y_position: 200)

recruiting_workflow.workflow_steps.create!(
  hr_steps.map.with_index { |step, index| { step: step, order_position: index + 1 } }
)

puts "✅ Creati 2 ruoli con workflows completi:"
puts "📊 Sales Manager: #{sales_role.workflows.count} workflows, #{sales_role.steps.count} steps"
puts "👥 HR Manager: #{hr_role.workflows.count} workflows, #{hr_role.steps.count} steps"
puts "🔄 Steps condivisi: #{Step.joins(:workflows).group('steps.id').having('COUNT(workflows.id) > 1').count.size}"
Ora testa tutto:
bash# Resetta i dati
rails db:drop db:create db:migrate db:seed

# Avvia il server
rails server

🎨 Editor visual drag & drop per posizionare step
📊 Dashboard analytics
🔄 Gestione versioning dei processi
👥 Assegnazione utenti ai ruoli


diario
programma
mappa

professionisti
user 
certificazioni
affiliazioni 
accreditamento



enum: content_type, content_type,1
_conf1g.ym
content: 0, rails40
# contenuto semplice
chapter: 1,
rails4b/ # sottosezione di un corso
section: 2,
# menu/nav, mostra figli
path: 3,
tree_questionaire: 4,
questionaire: 5, # insieme di corsi o sezioni
question: 6,
answer: 7, # domanda con opzioni (figli)
course: 8,
# contenitore di capitoli
option: 9
# opzione da scegliere
｝

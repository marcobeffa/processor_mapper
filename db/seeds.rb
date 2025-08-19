# db/seeds.rb (aggiorna per avere più dati realistici)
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

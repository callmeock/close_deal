# Workflow Status Instructions

## Overview
The workflow-status system tracks the current state of BMAD BMM workflows for your project. It answers the question: "What should I do now?"

## Usage

### Checking Status
Read the `docs/bmm-workflow-status.yaml` file to see:
- Current workflow phase
- Completed phases
- Next steps
- Workflow history

### Updating Status
When completing a workflow or phase:
1. Update the `status.last_updated` field
2. Mark the completed phase as `status: "completed"` with a `completed_date`
3. Update `current_phase` to the next phase
4. Add an entry to `workflow_history`
5. Update `next_steps` with actionable items

### Workflow Phases
The standard workflow phases are:
1. **init** - Project initialization (completed)
2. **discovery** - Product discovery and research
3. **design** - UX/UI design and wireframing
4. **planning** - Technical planning and architecture
5. **development** - Feature development
6. **testing** - Testing and quality assurance
7. **deployment** - Deployment and release

## Next Steps After Init
After running `workflow-init`, consider:
- Running `domain-research` for market analysis
- Running `product-brief` for product documentation
- Running `brainstorm-project` for feature ideation
- Running `create-epics-and-stories` for sprint planning

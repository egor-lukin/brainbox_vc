module Workflows
  class MonthlyUpdateSummarizationWorkflowJob < ApplicationJob
    def perform(monthly_update_id)
      MonthlyUpdateSummarizationWorkflow.new(
        monthly_update: MonthlyUpdate.find(monthly_update_id)
      ).run
    end
  end
end

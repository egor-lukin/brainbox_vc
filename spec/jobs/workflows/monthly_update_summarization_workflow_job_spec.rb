require 'rails_helper'

RSpec.describe Workflows::MonthlyUpdateSummarizationWorkflowJob, type: :job do
  let(:monthly_update) { create(:monthly_update) }

  describe "#perform" do
    let(:mock_workflow) { instance_double(MonthlyUpdateSummarizationWorkflow, run: nil) }

    before do
      allow(MonthlyUpdateSummarizationWorkflow).to receive(:new).and_return(mock_workflow)
    end

    it "instantiates the workflow with the monthly_update and calls run" do
      described_class.new.perform(monthly_update.id)
      expect(MonthlyUpdateSummarizationWorkflow).to have_received(:new).with(
        monthly_update: monthly_update
      )
      expect(mock_workflow).to have_received(:run)
    end
  end
end

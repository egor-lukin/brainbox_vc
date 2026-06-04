class MonthlyUpdateSummarizationWorkflow
  def initialize(monthly_update:)
    @monthly_update = monthly_update
  end

  def run
    @monthly_update.update!(status: :agent_processing_started)

    result = SummarizationAgent.new(transcript: @monthly_update.raw_transcript_text).run

    @monthly_update.update!(
      ai_raw_response: result[:raw_response],
      ai_summary: result[:summary],
      ai_risks: result[:risks],
      ai_requests: result[:requests],
      ai_hypothesys: result[:hypothesys],
      ai_next_steps: result[:next_steps]
    )

    # TODO parallelize
    Array(@monthly_update.ai_hypothesys).each do |hypothesis|
      MatcherAgent.new(hypothesis: hypothesis, monthly_update: @monthly_update).run
    end

    @monthly_update.update!(status: :agent_processing_completed)
  rescue => e
    @monthly_update.update!(status: :agent_processing_failed)
    raise
  end
end

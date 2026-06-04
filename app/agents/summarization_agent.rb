# app/agents/summarization_agent.rb
class SummarizationAgent
  SCHEMA = {
    type: "object",
    properties: {
      summary: { type: "string", description: "Overall summary of the monthly update" },
      risks: { type: "array", items: { type: "string" }, description: "Identified risks" },
      requests: { type: "array", items: { type: "string" }, description: "Requests from the startup" },
      hypothesys: { type: "array", items: { type: "string" }, description: "Hypotheses identified in the update" },
      next_steps: { type: "array", items: { type: "string" }, description: "Recommended next steps" }
    },
    required: %w[summary risks requests hypothesys next_steps],
    additionalProperties: false
  }.freeze

  def initialize(transcript:)
    @transcript = transcript
  end

  def run
    chat = Ai::Chat.create!(agent_type: :summary_agent)
    response = chat.with_schema(SCHEMA).ask(prompt)
    content = response.content
    {
      raw_response: content.to_json,
      summary: content["summary"],
      risks: content["risks"],
      requests: content["requests"],
      hypothesys: content["hypothesys"],
      next_steps: content["next_steps"]
    }
  end

  private

  def prompt
    <<~PROMPT
      Analyze the following monthly startup update transcript and extract structured information.

      Transcript:
      #{@transcript}
    PROMPT
  end
end

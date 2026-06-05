# app/agents/summarization_agent.rb
class SummarizationAgent
  SCHEMA = {
    type: "object",
    properties: {
      summary: { type: "string", description: "Общее резюме ежемесячного обновления" },
      risks: { type: "array", items: { type: "string" }, description: "Выявленные риски" },
      requests: { type: "array", items: { type: "string" }, description: "Запросы от стартапа" },
      hypothesys: { type: "array", items: { type: "string" }, description: "Гипотезы, выявленные в обновлении" },
      next_steps: { type: "array", items: { type: "string" }, description: "Рекомендуемые следующие шаги" }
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
      Проанализируй следующий транскрипт ежемесячного обновления стартапа и извлеки структурированную информацию.

      Транскрипт:
      #{@transcript}
    PROMPT
  end
end

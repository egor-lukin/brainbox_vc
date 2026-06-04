class MatcherAgent
  def initialize(hypothesis:, monthly_update:)
    @hypothesis = hypothesis
    @monthly_update = monthly_update
  end

  def run
    mentors = User.independent_mentor.includes(:mentor_card)
    mentor_list = format_mentor_list(mentors)

    system_content = "You are a mentor matching assistant for a startup accelerator.\n\n" \
                     "Available mentors:\n#{mentor_list}"

    chat = Ai::Chat.create!(agent_type: :matcher_agent)
    chat.add_message(role: :system, content: system_content)
    chat = chat.with_tool(SuggestMentorTool.new(monthly_update: @monthly_update))
    chat.ask(<<~PROMPT)
      Find the best matching mentors for this startup hypothesis.
      Call the suggest_mentor tool up to 5 times, once for each of the best-matching mentors.

      Hypothesis: #{@hypothesis}
    PROMPT
  end

  private

  def format_mentor_list(mentors)
    mentors.map do |mentor|
      card = mentor.mentor_card
      parts = [ "ID: #{mentor.id}", "Name: #{mentor.first_name} #{mentor.last_name}" ]
      parts << "Position: #{card.current_position}" if card&.current_position.present?
      parts << "Expertise: #{card.expertise}" if card&.expertise.present?
      parts.join(" | ")
    end.join("\n")
  end
end

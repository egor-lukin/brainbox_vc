class MatcherAgent
  def initialize(hypothesis:, monthly_update:)
    @hypothesis = hypothesis
    @monthly_update = monthly_update
  end

  def run
    mentors = User.suggested_mentors.includes(:mentor_card)
    mentor_list = format_mentor_list(mentors)

    system_content = "Ты помощник по подбору менторов для стартап-акселератора.\n\n" \
                     "Доступные менторы:\n#{mentor_list}"

    chat = Ai::Chat.create!(agent_type: :matcher_agent)
    chat.add_message(role: :system, content: system_content)
    chat = chat.with_tool(SuggestMentorTool.new(monthly_update: @monthly_update))
    chat.ask(<<~PROMPT)
      Найди наиболее подходящих менторов для данной гипотезы стартапа.
      Вызови инструмент suggest_mentor до 5 раз — по одному разу для каждого из лучших подходящих менторов.

      Гипотеза: #{@hypothesis}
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

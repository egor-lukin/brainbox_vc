class SuggestMentorTool < RubyLLM::Tool
  description "Suggest a mentor for a startup hypothesis based on expertise match"

  param :mentor_id, type: :integer, desc: "The mentor's user ID"
  param :hypothesis, type: :string, desc: "The startup hypothesis being addressed"
  param :explanation, type: :string, desc: "Why this mentor matches the hypothesis"
  param :score, type: :integer, desc: "Match score from 0 (no match) to 100 (perfect match)"

  def initialize(monthly_update:)
    @monthly_update = monthly_update
  end

  def execute(mentor_id:, hypothesis:, explanation:, score:)
    mentor = User.independent_mentor.find(mentor_id)
    @monthly_update.mentor_suggestions.create!(
      mentor: mentor,
      hypotheses: hypothesis,
      explanation: explanation,
      score: score
    )
    "Suggested #{mentor.first_name} #{mentor.last_name} with score #{score}"
  end
end

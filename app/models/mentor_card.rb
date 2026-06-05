class MentorCard < ApplicationRecord
  belongs_to :mentor, class_name: "User"

  enum :participation_format, {
    time_on_equity: "time_on_equity",
    resources_on_equity: "resources_on_equity",
    time_and_money: "time_and_money",
    unknown: "unknown"
  }

  store_accessor :info,
    :full_name, :age, :city, :current_role, :strengths, :achievements,
    :entrepreneurship_years, :top_industries, :has_mentoring_experience,
    :mentoring_experience_details, :preferred_startup_industries,
    :available_2h_monthly, :open_to_board, :willing_to_invest,
    :investment_details, :interested_in_equity, :superpower,
    :preferred_stages, :help_topics

  validates :mentor_id, uniqueness: true

  before_save :update_status

  SCALAR_REQUIRED_FIELDS = %i[
    full_name age city current_role strengths achievements
    entrepreneurship_years top_industries has_mentoring_experience
    preferred_startup_industries available_2h_monthly open_to_board
    willing_to_invest interested_in_equity superpower
  ].freeze

  ARRAY_REQUIRED_FIELDS = %i[preferred_stages help_topics].freeze

  def completed?
    SCALAR_REQUIRED_FIELDS.all? { |f| send(f).present? } &&
      ARRAY_REQUIRED_FIELDS.all? { |f| Array(send(f)).reject(&:blank?).any? }
  end

  private

  def update_status
    self.status = completed? ? "completed" : "pending"
  end
end

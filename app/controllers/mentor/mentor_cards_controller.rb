class Mentor::MentorCardsController < Mentor::BaseController
  skip_before_action :require_mentor_card!

  def edit
    @mentor_card = Current.session.user.mentor_card ||
                   Current.session.user.build_mentor_card
  end

  def update
    @mentor_card = Current.session.user.mentor_card ||
                   Current.session.user.build_mentor_card
    if @mentor_card.update(mentor_card_params)
      if @mentor_card.completed?
        redirect_to mentor_dashboard_path, notice: "Профиль сохранён."
      else
        redirect_to edit_mentor_mentor_card_path, notice: "Данные сохранены. Заполните оставшиеся поля."
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def mentor_card_params
    params.require(:mentor_card).permit(
      :full_name, :age, :city, :current_role, :strengths, :achievements,
      :entrepreneurship_years, :top_industries, :has_mentoring_experience,
      :mentoring_experience_details, :preferred_startup_industries,
      :available_2h_monthly, :open_to_board, :willing_to_invest,
      :investment_details, :interested_in_equity, :superpower,
      preferred_stages: [], help_topics: []
    )
  end
end

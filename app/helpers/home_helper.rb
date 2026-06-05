module HomeHelper
  def dashboard_path(user)
    if user.independent_mentor?
      return mentor_dashboard_path
    end

    if user.partner_mentor?
      return partner_dashboard_path
    end

    if user.admin?
      return admin_dashboard_path
    end

    root_path
  end
end

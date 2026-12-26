class InfosController < ApplicationController
  # Pages d'informations publiques (accessibles connecté ou non)
  # Rassemblent les contenus de l'accueil en sous-pages dédiées
  skip_before_action :authenticate_user!

  def index; end

  def videos; end

  def planning_trainings
    @next_dates = upcoming_dates(Session.trainings)
  end

  def planning_season
    @next_dates = upcoming_dates(Session.all)
  end

  def internal_rules; end

  def reservations_leads; end

  def brochure; end

  def registration_rules; end

  private

  def upcoming_dates(scope)
    return [] unless can?(:read, Session)

    scope.held.upcoming.ordered_by_start.where.not(session_type: "coaching_prive").limit(3)
  end
end

# frozen_string_literal: true

# Écran d'accueil du joueur connecté (« Mon terrain »).
class HomeController < ApplicationController
  # Rails résout le layout par nom de contrôleur : sans cette ligne, `home`
  # capterait `layouts/home.html.erb`, qui est le layout de la page publique
  # qui inclut son propre pied de page.
  layout "application"

  before_action :authenticate_user!

  def show
    return redirect_to admin_root_path if current_user.financial_manager? && !can?(:read, Session)

    day = selected_day
    matches = Session.held.in_week(day.beginning_of_week.in_time_zone).ordered_by_start.includes(:terrain, :user, :levels)
    events = Sessions::CalendarEvents.new(
      user: current_user, sessions: matches, url_for: ->(match) { session_path(match, date: day.iso8601, view: "calendar") }
    )
    @agenda = Sessions::MobileAgenda.new(events: events.sessions, user: current_user, date_param: day.iso8601)
    return render partial: "planning", locals: { agenda: @agenda } if turbo_frame_request_id == "club-planning"

    @dashboard = Home::Dashboard.new(user: current_user)
  end

  private

  def selected_day
    date = params[:date]
    return Date.current unless date.is_a?(String) && date.match?(/\A20\d{2}-\d{2}-\d{2}\z/)

    Date.iso8601(date)
  rescue Date::Error
    Date.current
  end
end

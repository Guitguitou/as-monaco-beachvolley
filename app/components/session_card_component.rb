# frozen_string_literal: true

# Carte de session « heure d'abord », comme une ligne de tableau de marque.
#
# L'heure et les places sont les chiffres forts : ce sont les deux critères d'un
# joueur. Le terrain est un repère de couleur, le type une icône. Le rouge ne sert
# qu'au statut « Inscrit » et au bouton d'inscription, qui agit sans quitter la page.
class SessionCardComponent < ApplicationComponent
  MAX_AVATARS = 4

  def initialize(state:, return_params: {})
    @state = state
    @return_params = return_params
  end

  def dom_id
    "session_card_#{session.id}"
  end

  private

  attr_reader :state, :return_params

  delegate :session, :registration, :waitlisted?, :off_level?, :confirmed_count, :action, :action_label,
           :destructive_action?, :actionable?, :confirmed_participants,
           :weekly_secondary?, :weekly_badge_label, :weekly_notice,
           to: :state

  def card_classes
    "flex flex-col bg-white border border-gray-200 rounded-none p-4 " \
      "transition-colors duration-150 hover:border-gray-400" +
      (session.cancelled? ? " grayscale" : "")
  end

  delegate :title, :day_label, :full_label, :cancellation_label, to: :schedule

  def schedule
    @schedule ||= Sessions::Schedule.new(session)
  end

  def price_label
    credits_label(session.price)
  end

  def extra_participants
    [ confirmed_participants.size - MAX_AVATARS, 0 ].max
  end

  # L'inscription et la désinscription passent par la même route REST.
  # `from: "card"` indique au contrôleur de répondre en Turbo Stream, pour
  # remplacer cette carte au lieu de rediriger vers la fiche session.
  def register_path
    helpers.session_registrations_path(session, return_params.merge(from: "card"))
  end

  def unregister_path
    helpers.session_registration_path(session, return_params.merge(id: "current", from: "card"))
  end

  def action_params
    action == :waitlist ? { waitlist: true } : {}
  end
end

# frozen_string_literal: true

# La prochaine session du joueur, en grand, en tête de « Mon terrain ».
#
# C'est la réponse à la seule question qu'il se pose en ouvrant l'app.
class NextSessionComponent < ApplicationComponent
  MAX_AVATARS = 6

  def initialize(registration:)
    @registration = registration
  end

  private

  attr_reader :registration

  def session
    registration.session
  end

  def waitlisted?
    registration.waitlisted?
  end

  delegate :title, :day_label, :time_range, :terrain_label, to: :schedule

  def schedule
    @schedule ||= Sessions::Schedule.new(session)
  end

  def match_day?
    session.start_at.to_date == Date.current
  end

  def kicker
    return "Ta prochaine session, en liste d'attente" if waitlisted?
    return "Ta prochaine session" unless match_day?

    session.start_at.hour >= 17 ? "Ce soir, on joue" : "Aujourd'hui, on joue"
  end

  # Compte à rebours en clair : « aujourd'hui », « demain », « dans 3 jours ».
  def countdown
    return "en cours" if session.start_at.past?
    return "dans #{helpers.time_until(session.start_at)}" if match_day?

    days = (session.start_at.to_date - Date.current).to_i

    case days
    when 1 then "demain"
    when 2..6 then "dans #{days} jours"
    else "dans #{days / 7} semaine#{'s' if days / 7 > 1}"
    end
  end

  def teammates
    @teammates ||= session.registrations
      .select { |r| r.confirmed? && r.user_id != registration.user_id }
      .sort_by { |r| r.created_at || Time.current }
      .map(&:user)
      .compact
  end

  def extra_teammates
    [ teammates.size - MAX_AVATARS, 0 ].max
  end

  def teammates_sentence
    return "Personne d'autre pour l'instant" if teammates.empty?

    names = teammates.first(2).map { |u| u.first_name.presence || u.full_name }
    others = teammates.size - names.size

    return "Avec #{names.to_sentence(two_words_connector: ' et ', last_word_connector: ' et ')}" if others.zero?

    "Avec #{names.join(', ')} et #{others} autre#{'s' if others > 1}"
  end
end

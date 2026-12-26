# frozen_string_literal: true

# Bandeau des sept jours d'un planning (Sessions::MobileAgenda) : semaine
# précédente et suivante, jour choisi à l'encre, un point par session, une
# barre rouge quand le joueur en est.
#
#   render WeekStripComponent.new(agenda: @agenda, title: "Planning",
#                                 path: ->(date) { home_path(date: date) })
class WeekStripComponent < ApplicationComponent
  MINE = %w[registered waitlisted].freeze
  MAX_DOTS = 3

  def initialize(agenda:, path:, title:)
    @agenda = agenda
    @path = path
    @title = title
  end

  private

  attr_reader :agenda, :path, :title

  # Les sessions du joueur d'abord : elles restent visibles un jour chargé.
  def dots(day)
    day.statuses.partition { |status| MINE.include?(status) }.flatten.first(MAX_DOTS)
  end

  # Commence par le texte visible (« sam 26 »), puis dit ce que les points montrent.
  def day_label(day)
    mine = day.statuses.count { |status| MINE.include?(status) }
    [ "#{l(day.date, format: "%a").first(3)} #{l(day.date, format: "%-d %B")}",
      ("aujourd'hui" if day.today?),
      day.statuses.empty? ? "aucune session" : helpers.pluralize(day.statuses.size, "session", plural: "sessions"),
      ("dont #{mine} à toi" if mine.positive?) ].compact.join(", ")
  end
end

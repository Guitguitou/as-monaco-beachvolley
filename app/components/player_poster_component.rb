# frozen_string_literal: true

# L'affiche du joueur : ses sessions sur le sable en grand, à partager en image.
# Elle est dessinée dans le navigateur (poster_controller) et ne quitte
# l'appareil que si le joueur la partage.
class PlayerPosterComponent < ApplicationComponent
  def initialize(user:, stats:)
    @user = user
    @stats = stats
  end

  private

  attr_reader :user, :stats

  def name = user.first_name.presence || user.full_name

  def lines
    [
      helpers.fr_pluralize(stats.trainings_played, "entraînement"),
      helpers.fr_pluralize(stats.free_plays_played, "jeu libre", "jeux libres"),
      ("#{stats.rank_in_group}#{stats.rank_in_group == 1 ? 'er' : 'e'} du groupe #{stats.level.name}" if stats.ranked?)
    ].compact
  end

  def unit = stats.sessions_played < 2 ? "session sur le sable" : "sessions sur le sable"
end

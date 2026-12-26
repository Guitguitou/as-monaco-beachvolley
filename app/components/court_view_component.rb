# frozen_string_literal: true

# Le terrain vu du ciel : les inscrits posés sur le sable, les places libres en
# pointillé. Illustration seulement (masquée aux lecteurs d'écran) : la liste des
# participants juste en dessous porte la même information, et la position sur le
# terrain ne dit rien des équipes ni des postes.
class CourtViewComponent < ApplicationComponent
  MAX_SPOTS = 16

  def initialize(session:, players:, current_user: nil)
    @session = session
    @players = players
    @current_user = current_user
  end

  def render? = players.any? || session.max_players.to_i.positive?

  private

  attr_reader :session, :players, :current_user

  # Un joueur sur deux de chaque côté du filet : les deux camps se remplissent ensemble.
  def sides
    spots.each_with_index.partition { |_, index| index.even? }.map { |side| side.map(&:first) }
  end

  def spots
    total = [ session.max_players.to_i, players.size ].max
    Array.new([ total, MAX_SPOTS ].min) { |index| players[index] }
  end

  def overflow = [ [ session.max_players.to_i, players.size ].max - MAX_SPOTS, 0 ].max

  def me?(player) = current_user.present? && player == current_user

  def short_name(player) = me?(player) ? "Toi" : player.first_name.presence || player.full_name
end

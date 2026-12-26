# frozen_string_literal: true

# Jauge de places : le nombre de places restantes en toutes lettres, et une case
# par place, pleine quand elle est prise. Sans limite de joueurs, seul le nombre
# d'inscrits s'affiche.
#
#   render SpotsGaugeComponent.new(confirmed: 5, max: 8)
#   render SpotsGaugeComponent.new(confirmed: 5, max: 8, compact: true)  # fin de ligne
class SpotsGaugeComponent < ApplicationComponent
  MAX_CELLS = 16

  def initialize(confirmed:, max:, compact: false)
    @confirmed = confirmed.to_i
    @max = max
    @compact = compact
  end

  private

  attr_reader :confirmed, :max, :compact

  def label
    spots_left_label(confirmed, max) || helpers.fr_pluralize(confirmed, "inscrit")
  end

  def limited? = max.to_i.positive?

  def cells = [ max.to_i, MAX_CELLS ].min

  # Au-delà de seize places, chaque case en résume plusieurs : la jauge n'est
  # vide que sans inscrit, et pleine que lorsque la session l'est.
  def taken
    return 0 if confirmed.zero?
    return cells if confirmed >= max

    (confirmed * cells / max.to_f).round.clamp(1, cells - 1)
  end
end

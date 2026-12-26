# frozen_string_literal: true

# La liste d'attente vue par celui qui attend : sa place dans la file, et si son
# solde lui permet de prendre celle qui se libère. Sans pronostic : personne ne
# sait qui se désinscrira.
class WaitlistQueueComponent < ApplicationComponent
  MAX_SPOTS = 8

  def initialize(position:, size:, cost:, missing:)
    @position = position
    @size = size
    @cost = cost
    @missing = missing
  end

  private

  attr_reader :position, :size, :cost, :missing

  def spots = (1..[ size, MAX_SPOTS ].min)

  def headline
    return "Tu es le prochain" if position == 1

    "#{position - 1} #{position == 2 ? 'joueur' : 'joueurs'} avant toi"
  end
end

# frozen_string_literal: true

# Carte d'une catégorie de classement (Records, Jeu libre…) : en-tête avec
# icône, sélecteur optionnel, puis le podium en contenu.
class LeaderboardCardComponent < ApplicationComponent
  renders_one :switcher

  def initialize(category:, icon:)
    @category = category
    @icon = icon
  end

  private

  attr_reader :category, :icon
end

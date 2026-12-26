# frozen_string_literal: true

# Une offre de la boutique : son nom, son prix en grand, ses détails, puis
# l'achat. Les cinq rayons (crédits, licence, stages, tournois, équipements)
# partagent cette carte.
#
#   render PackCardComponent.new(title: pack.name, description: pack.description, amount: pack.amount_eur) do |card|
#     card.with_actions { render ButtonComponent.new(...) { "Acheter" } }
#     "Détails"
#   end
#
# `notice` coiffe la carte d'un bandeau, pour l'offre conseillée.
class PackCardComponent < ApplicationComponent
  renders_one :actions

  def initialize(title:, amount:, description: nil, notice: nil)
    @title = title
    @amount = amount
    @description = description
    @notice = notice
  end

  private

  attr_reader :title, :amount, :description, :notice

  def price
    helpers.number_to_currency(amount, unit: "€", format: "%n %u", separator: ",", delimiter: " ", precision: (amount % 1).zero? ? 0 : 2)
  end
end

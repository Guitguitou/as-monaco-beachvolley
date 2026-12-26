# frozen_string_literal: true

# Une session dans un créneau (CourtSlotComponent) : son titre, son terrain et
# quelques détails. Le contenu du bloc s'affiche à droite : statut ou places.
#
#   render CourtLineComponent.new(href: session_path(s), title: s.title,
#                                 terrain: TerrainTagComponent.for(s.terrain),
#                                 details: [ "300 crédits" ]) { "3 places" }
class CourtLineComponent < ApplicationComponent
  def initialize(href:, title:, terrain:, details: [], data: {})
    @href = href
    @title = title
    @terrain = terrain
    @details = details.compact_blank
    @data = data
  end

  private

  attr_reader :href, :title, :terrain, :details, :data
end

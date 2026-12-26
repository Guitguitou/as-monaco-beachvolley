# frozen_string_literal: true

# Repère de terrain : un carré à sa couleur (Terrains::Palette), puis son nom.
#
#   render TerrainTagComponent.new(name: terrain.name, color: terrain.color)
#   render TerrainTagComponent.for(session.terrain)  # rien si aucun terrain
class TerrainTagComponent < ApplicationComponent
  def self.for(terrain) = new(name: terrain&.name, color: terrain&.color)

  def initialize(name:, color:)
    @name = name
    @color = color
  end

  def render? = @name.present?

  def call
    tag.span(class: [ "terrain-tag", ("terrain-#{@color}" if @color) ]) do
      safe_join([ tag.i(aria: { hidden: true }), @name ])
    end
  end
end

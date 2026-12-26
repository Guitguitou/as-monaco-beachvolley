# frozen_string_literal: true

require "rails_helper"

RSpec.describe TerrainTagComponent, type: :component do
  it "affiche le nom du terrain et sa couleur" do
    render_inline(described_class.for(build(:terrain, name: "Terrain 1", color: "ocean")))

    expect(page).to have_css(".terrain-tag.terrain-ocean", text: "Terrain 1")
  end

  it "ne rend rien sans terrain" do
    render_inline(described_class.for(nil))

    expect(page).to have_no_css(".terrain-tag")
  end
end

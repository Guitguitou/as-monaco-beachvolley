# frozen_string_literal: true

require "rails_helper"

RSpec.describe CourtLineComponent, type: :component do
  it "relie le titre, le terrain, les détails et le statut à la session" do
    render_inline(described_class.new(href: "/sessions/1", title: "Jeu libre", details: [ "300 crédits", nil ],
                                      terrain: TerrainTagComponent.new(name: "Terrain 2", color: "ink"),
                                      data: { turbo_frame: "session_preview" })) { "3 places" }

    link = page.find("a.court-line[href='/sessions/1'][data-turbo-frame='session_preview']")
    expect(link).to have_text("Jeu libre")
    expect(link).to have_text("Terrain 2")
    expect(link).to have_text("3 places")
    expect(link).to have_css(".court-line-details > span", text: "300 crédits", count: 1)
  end
end

# frozen_string_literal: true

require "rails_helper"

RSpec.describe CourtViewComponent, type: :component do
  let(:me) { build_stubbed(:user, first_name: "Zoé") }
  let(:mate) { build_stubbed(:user, first_name: "Léo") }

  it "pose les inscrits et dessine les places libres, sans doubler la liste à l'oral" do
    render_inline(described_class.new(session: build_stubbed(:session, max_players: 6), players: [ me, mate ], current_user: me))

    expect(page).to have_css('.club-court[aria-hidden="true"]')
    expect(page).to have_css(".club-court-side", count: 2)
    expect(page).to have_css(".club-court-free", count: 4)
    expect(page).to have_text("Toi").and have_text("Léo")
  end

  it "résume au-delà de seize places" do
    render_inline(described_class.new(session: build_stubbed(:session, max_players: 20), players: [ me ]))

    expect(page).to have_css(".club-court-spot", count: 16)
    expect(page).to have_text("et 4 de plus")
  end

  it "met « Toi » en avant autrement que par la couleur" do
    render_inline(described_class.new(session: build_stubbed(:session, max_players: 4), players: [ mate, me ], current_user: me))

    expect(page).to have_css(".club-court-spot.is-me", count: 1, text: "Toi")
  end

  it "ne pose jamais deux places au même endroit, quel que soit le nombre de places" do
    (1..16).each do |max|
      render_inline(described_class.new(session: build_stubbed(:session, max_players: max), players: []))
      points = page.all(".club-court-spot").map { |spot| spot[:style].scan(/(?:left|top):([\d.]+)%/).flatten.map(&:to_f) }

      expect(points.size).to eq(max)
      expect(points.flatten).to all(be_between(5, 95))
      # Un avatar occupe environ 12 % de la largeur et 8 % de la hauteur sur mobile.
      points.combination(2) { |(x1, y1), (x2, y2)| expect((x1 - x2).abs > 12 || (y1 - y2).abs > 8).to be(true), "#{max} places" }
    end
  end

  it "décale les joueurs d'un même camp en profondeur" do
    render_inline(described_class.new(session: build_stubbed(:session, max_players: 4), players: []))

    page.all(".club-court-side").each do |side|
      tops = side.all(".club-court-spot").map { |spot| spot[:style][/top:([\d.]+)/, 1].to_f }
      expect((tops.first - tops.last).abs).to be > 8
    end
  end
end

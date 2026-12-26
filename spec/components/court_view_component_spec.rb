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
end

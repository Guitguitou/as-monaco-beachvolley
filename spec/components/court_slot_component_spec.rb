# frozen_string_literal: true

require "rails_helper"

RSpec.describe CourtSlotComponent, type: :component do
  let(:starts_at) { Time.zone.local(2026, 9, 14, 18, 30) }

  it "écrit l'heure une seule fois, au-dessus de son contenu" do
    render_inline(described_class.new(starts_at: starts_at, ends_at: starts_at + 90.minutes)) { "Terrain 1" }

    expect(page).to have_css(".court-slot h3", text: "18:30 – 20:00", count: 1)
    expect(page).to have_css("h3 time[datetime='#{starts_at.iso8601}']")
    expect(page).to have_no_css("h3 b")
    expect(page).to have_text("Terrain 1")
  end

  it "précise le jour sur demande" do
    render_inline(described_class.new(starts_at: starts_at, ends_at: starts_at + 90.minutes, day: starts_at))

    expect(page).to have_css("h3 b", text: "14 sep")
  end
end

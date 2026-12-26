# frozen_string_literal: true

require "rails_helper"

RSpec.describe NextSessionComponent, type: :component do
  include ActiveSupport::Testing::TimeHelpers

  let(:evening) { Time.zone.local(2027, 1, 20, 18, 30) }
  let(:match) { create(:session, :jeu_libre, start_at: evening, end_at: evening + 90.minutes) }
  let(:registration) { create(:registration, session: match, user: create(:user), status: :confirmed) }

  def render_at(time)
    travel_to(evening - 4.days) { registration }
    travel_to(time) { render_inline(described_class.new(registration: registration)) }
  end

  it "passe en mode jour J : compte à rebours, itinéraire, désistement" do
    render_at(evening - 135.minutes)

    expect(page).to have_css(".is-match-day.terrain-#{match.terrain.color}")
    expect(page).to have_text(/Ce soir, on joue · dans 2h15/, normalize_ws: true)
    expect(page).to have_link("Itinéraire")
    expect(page).to have_button("Je ne peux plus venir")
  end

  it "reste sobre avant le jour J" do
    render_at(evening - 3.days)

    expect(page).to have_text("Ta prochaine session · dans 3 jours", normalize_ws: true)
    expect(page).to have_no_link("Itinéraire")
  end

  it "reste affichée pendant la session" do
    render_at(evening + 10.minutes)

    expect(page).to have_text("en cours")
  end
end

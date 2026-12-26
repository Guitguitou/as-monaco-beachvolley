# frozen_string_literal: true

require "rails_helper"

RSpec.describe WeekStripComponent, type: :component do
  let(:events) do
    %w[open open open registered].map { |status| { start: "2026-09-16T18:00:00+02:00", status: status } }
  end
  let(:agenda) { Sessions::MobileAgenda.new(events: events, user: build(:user), date_param: "2026-09-14") }

  before { render_inline(described_class.new(agenda: agenda, title: "Planning", path: ->(date) { "/planning?date=#{date}" })) }

  it "propose les sept jours et marque le jour choisi" do
    expect(page).to have_css("nav a", count: 7)
    expect(page).to have_css("nav a[aria-current='date'][href='/planning?date=2026-09-14']", count: 1)
  end

  it "mène aux semaines voisines" do
    expect(page).to have_css("a[aria-label='Semaine précédente'][href='/planning?date=2026-09-07']")
    expect(page).to have_css("a[aria-label='Semaine suivante'][href='/planning?date=2026-09-21']")
  end

  it "garde la session du joueur visible un jour chargé" do
    day = page.find("a[href='/planning?date=2026-09-16']")

    expect(day).to have_css(".club-days-dots i", count: 3)
    expect(day).to have_css(".club-days-dots i.is-mine", count: 1)
  end

  it "dit au lecteur d'écran ce que montrent les points" do
    expect(page.find("a[href='/planning?date=2026-09-16']")["aria-label"]).to eq("mer 16 septembre, 4 sessions, dont 1 à toi")
    expect(page.find("a[href='/planning?date=2026-09-17']")["aria-label"]).to eq("jeu 17 septembre, aucune session")
  end
end

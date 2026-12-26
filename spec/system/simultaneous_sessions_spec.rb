require "rails_helper"

RSpec.describe "Trois terrains sur le même créneau", type: :system, js: true do
  it "regroupe les horaires identiques et garde un accès par terrain" do
    login_as create(:user), scope: :user
    start = Date.current.tomorrow.in_time_zone.change(hour: 18, min: 30)
    courts = (1..3).map do |n|
      create(:session, :jeu_libre, title: "Partie #{n}", terrain: "Terrain #{n}",
             start_at: start, end_at: start + 90.minutes)
    end

    visit home_path(date: start.to_date)
    expect(page).to have_css(".court-slot h3", text: "18h30 – 20h00", count: 1)
    courts.each do |match|
      expect(page).to have_link(match.title, href: session_path(match, date: start.to_date, view: "calendar"))
    end

    page.current_window.resize_to(1400, 1000)
    visit sessions_path(date: start.to_date)
    expect(page).to have_css(".parallel-slot", count: 1)
    expect(page).to have_css(".parallel-slot button", count: 3)
    find(".parallel-slot button", text: "Partie 3").click
    expect(page).to have_css("#session_preview", text: "Terrain 3")
    page.send_keys(:escape)
    page.current_window.resize_to(390, 844)
    expect(page).to have_css(".court-line", count: 3)
    find(".court-line", text: "Partie 1").click
    expect(page).to have_css("#session_preview", text: "Terrain 1")
  end
end

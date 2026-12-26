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
    expect(page).to have_css(".court-slot h3", text: /18:30\s+– 20:00/, count: 1)
    courts.each do |match|
      expect(page).to have_link(match.title, href: session_path(match, date: start.to_date, view: "calendar"))
    end

    page.current_window.resize_to(1400, 1000)
    visit sessions_path(date: start.to_date)
    expect(page).to have_css(".parallel-slot", count: 1)
    expect(page).to have_css(".parallel-slot button", count: 3)
    find(".parallel-slot button", text: "Partie 3").click
    expect(page).to have_css("#session_preview", text: /terrain 3/i)
    page.send_keys(:escape)
    find(".parallel-slot button", text: "Partie 2").send_keys(:enter)
    expect(page).to have_css("#session_preview", text: /terrain 2/i)
    page.send_keys(:escape)
    page.current_window.resize_to(390, 844)
    expect(page).to have_css(".court-line", count: 3)
    find(".court-line", text: "Partie 1").click
    expect(page).to have_css("#session_preview", text: /terrain 1/i)
  end

  it "ouvre la semaine sur la soirée, même quand une session se joue le matin" do
    login_as create(:user), scope: :user
    day = Date.current.tomorrow.in_time_zone
    [ 8, 19 ].each do |hour|
      create(:session, :jeu_libre, title: "À #{hour}h", start_at: day.change(hour: hour), end_at: day.change(hour: hour + 1, min: 30))
    end
    page.current_window.resize_to(1400, 900)

    visit sessions_path(date: day.to_date)
    expect(page).to have_css(".fc-event", text: "À 19h")
    sleep 0.2
    visible = page.evaluate_script(<<~JS)
      (() => {
        const scroller = [...document.querySelectorAll('.fc-scroller-liquid-absolute')].pop().getBoundingClientRect()
        const event = [...document.querySelectorAll('.fc-event')].find((e) => e.textContent.includes('À 19h')).getBoundingClientRect()
        return event.top >= scroller.top && event.top < scroller.bottom
      })()
    JS
    expect(visible).to be(true)
  end
end

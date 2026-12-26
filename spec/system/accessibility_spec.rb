require "rails_helper"

RSpec.describe "Clavier et lecteurs d'écran", type: :system, js: true do
  it "garde la saisie et le focus quand le tableau se filtre" do
    login_as create(:user, :admin), scope: :user
    create(:user, first_name: "Zoltan", last_name: "Varga")
    page.current_window.resize_to(1400, 1000)
    visit admin_users_path
    fill_in "q", with: "Zolt"
    expect(page).to have_css("tbody tr", count: 1)
    expect(page).to have_css('input[name="q"]:focus')
    page.send_keys("an")
    expect(page).to have_field("q", with: "Zoltan")
    expect(page).to have_current_path(/q=Zoltan/)
  end

  it "ouvre et ferme le menu de gestion au clavier sur mobile" do
    login_as create(:user, :admin), scope: :user
    page.current_window.resize_to(390, 844)
    visit admin_root_path
    find('button[aria-label="Ouvrir le menu de gestion"]').click
    expect(page).to have_css("dialog#admin-menu-mobile[open]")
    page.send_keys(:escape)
    expect(page).to have_no_css("dialog[open]")
    expect(page.evaluate_script("document.activeElement.getAttribute('aria-label')")).to eq("Ouvrir le menu de gestion")
  end

  it "annonce le jour et l'heure d'une session du calendrier" do
    login_as create(:user), scope: :user
    page.current_window.resize_to(1400, 1000)
    match = create(:session, :jeu_libre)
    visit sessions_path(view: "calendar", date: match.start_at.to_date.iso8601)
    label = find(".fc-event[aria-label], .court-rows button[aria-label]", match: :first)["aria-label"]
    expect(label).to include(match.start_at.strftime("%H:%M"), match.title)
  end

  it "garde le focus sur le jour choisi, puis sur la carte après l'inscription" do
    login_as create(:user).tap { |user| user.balance.update!(amount: 1000) }, scope: :user
    match = create(:session, :jeu_libre)
    visit home_path
    day = Date.current.end_of_week.iso8601
    day = Date.current.beginning_of_week.iso8601 if day == Date.current.iso8601
    find(".club-days a[href*='#{day}']").send_keys(:enter)
    expect(page).to have_css(".club-days a[aria-current='date'][href*='#{day}']:focus")

    visit sessions_path(view: "grid")
    within("#session_card_#{match.id}") { find_button("Je m'inscris").send_keys(:enter) }
    expect(page).to have_css("#session_card_#{match.id}", text: "Inscrit")
    expect(page).to have_css("#session_card_#{match.id} :focus")
  end
end

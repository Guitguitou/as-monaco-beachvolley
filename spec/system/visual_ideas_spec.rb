require "rails_helper"

RSpec.describe "Fiche et affiche", type: :system, js: true do
  let(:player) { create(:user, first_name: "Zoé") }

  before { login_as player, scope: :user }

  it "ouvre la fiche depuis une carte et y dessine le terrain" do
    match = create(:session, :jeu_libre)
    visit sessions_path(view: "grid")
    find("#session_card_#{match.id} a[data-controller='morph']").click
    expect(page).to have_current_path(%r{/sessions/#{match.id}})
    expect(page).to have_css(".club-court")
  end

  it "dessine l'affiche et la télécharge sans partage natif" do
    past = 3.days.ago.change(hour: 18)
    match = build(:session, :jeu_libre, start_at: past, end_at: past + 90.minutes)
    match.save!(validate: false)
    Registration.new(user: player, session: match, status: :confirmed).save!(validate: false)

    visit profile_path(tab: "season")
    expect(page).to have_css("canvas[aria-label^='Affiche de Zoé : 1 session sur le sable']")
    page.execute_script("navigator.canShare = undefined")
    click_button "Partager mon affiche", wait: 10
    expect(page).to have_button("Affiche téléchargée")
  end
end

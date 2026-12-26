require "rails_helper"

RSpec.describe "Navigation mobile", type: :system, js: true do
  it "ferme le menu au clavier et conserve la séance jusqu’à la boutique" do
    login_as create(:user), scope: :user
    match = create(:session, :jeu_libre)
    create(:pack)
    page.current_window.resize_to(390, 844)
    visit home_path
    trigger = find('button[aria-controls="club-menu-mobile"]')
    trigger.click
    expect(page).to have_css("dialog[open]")
    page.send_keys(:escape)
    expect(page).to have_no_css("dialog[open]")
    expect(page).to have_css('button[aria-expanded="false"]:focus')
    find("a", text: /Il te manque \d+ crédits · Recharger/i).click
    expect(page).to have_text("Plus petit pack suffisant")
    click_link "Retour à la session"
    expect(page).to have_current_path(session_path(match))
  end
end

RSpec.describe "Rayons de la boutique", type: :system, js: true do
  it "garde le rayon dans l'adresse et se parcourt au clavier" do
    login_as create(:user), scope: :user
    create(:pack)
    create(:pack, :licence)
    visit packs_path(rayon: "licence")
    expect(page).to have_css('[role="tab"][aria-selected="true"]', text: /licence/i)
    find('[role="tab"][aria-selected="true"]').send_keys(:left)
    expect(page).to have_css('[role="tab"][aria-selected="true"]:focus', text: /crédits/i)
    expect(page).to have_current_path(packs_path(rayon: "credits"))
  end
end

RSpec.describe "Navigation du staff", type: :system, js: true do
  it "propose le menu compact sur tablette et la gestion sur ordinateur" do
    login_as create(:user, :admin, :coach), scope: :user
    page.current_window.resize_to(1024, 800)
    visit home_path
    expect(page).to have_css('button[aria-label="Ouvrir le menu"]', text: "Menu")
    page.current_window.resize_to(1440, 900)
    find("summary", text: "Gestion").click
    expect(page).to have_link("Espace coach")
    click_link "Admin"
    expect(page).to have_current_path(admin_root_path)
  end

  it "donne accès aux fiches et aux filtres détaillés sur mobile" do
    login_as create(:user, :admin), scope: :user
    member = create(:user)
    page.current_window.resize_to(390, 844)
    visit admin_users_path
    expect(page).to have_link(href: admin_user_path(member))
    expect(page).to have_no_css("table")
    find("label", text: "Afficher / masquer").click
    expect(page).to have_css("table")
  end
end

RSpec.describe "Planning du club", type: :system, js: true do
  it "change le jour, ouvre la fiche et conserve la semaine sur mobile" do
    player = create(:user)
    login_as player, scope: :user
    start = Date.current.next_week.in_time_zone.change(hour: 18)
    match = create(:session, :jeu_libre, start_at: start, end_at: start + 90.minutes)
    page.current_window.resize_to(375, 812)
    visit home_path
    find('a[aria-label="Semaine suivante"]').click
    within "#club-planning" do
      expect(page).to have_css('a[aria-current="date"][href*="' + (Date.current + 7).iso8601 + '"]')
      first(".club-days a").click
      find(".court-line", text: match.title).click
    end
    expect(page).to have_current_path(session_path(match, date: start.to_date, view: "calendar"))
    click_link "Retour aux sessions"
    expect(page).to have_current_path(/date=#{start.to_date.iso8601}/)
  end
end

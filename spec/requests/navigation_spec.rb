require "rails_helper"

RSpec.describe "Navigation du club", type: :request do
  let(:player) { create(:user) }

  it "reprend le calendrier filtré après connexion" do
    path = sessions_path(view: "grid", date: "2027-01-21", for_me: "1")
    get path
    post user_session_path, params: { user: { email: player.email, password: "password123" } }
    expect(response).to redirect_to(path)
  end

  it "ne propose pas de liens interdits ni de licence inexistante" do
    user = create(:user, activated_at: nil)
    get sessions_path
    post user_session_path, params: { user: { email: user.email, password: "password123" } }
    expect(response).to redirect_to(packs_path)
    follow_redirect!
    expect(response.body).to include("Contacter le club")
    expect(response.body).not_to include("Prends ta licence", 'href="/tournois"', 'href="/equipements"')
  end

  it "sélectionne le plus petit pack suffisant et retrouve la séance sans inscription automatique" do
    sign_in player
    match = create(:session, :jeu_libre)
    pack = create(:pack, credits: 500)
    create(:pack, credits: 100)
    create(:pack, credits: 1000)
    context = { resume_session: match.id, view: "grid", for_me: "1" }
    get packs_path(context)
    expect(response.body).to include("Plus petit pack suffisant", "200 crédits")
    with_env("SHERLOCK_GATEWAY" => "fake", "SHERLOCK_API_KEY" => "test_secret") do
      post buy_pack_path(pack, context)
    end
    purchase = player.credit_purchases.last
    data = "transactionReference=#{purchase.sherlock_transaction_reference}|responseCode=00|amount=#{purchase.amount_cents}"
    with_env("SHERLOCK_API_KEY" => "test_secret", "SHERLOCK_SEAL_ALGO" => nil) do
      post checkout_return_path, params: { Data: data, Seal: Sherlock::Seal.new(secret: "test_secret").compute(data) }
    end
    receipt = response.location
    follow_redirect!
    expect(purchase.reload.status).to eq("paid")
    expect(response.parsed_body.at_css('a[href*="/sessions/"]')["href"]).to eq(session_path(match, view: "grid", for_me: "1"))
    expect(match.registrations).to be_empty
    match.update_column(:cancelled_at, Time.current)
    get receipt
    expect(response.body).not_to include("Revoir la session")
  end
end

RSpec.describe "Repères du joueur", type: :request do
  it "distingue les équipements, les stages et les séances du profil" do
    sign_in create(:user)
    { shop_products_path => "Boutique", stages_path => nil, me_sessions_path => "Profil" }.each do |path, label|
      get path
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.at_css('nav[aria-label="Navigation principale"] [aria-current]')&.text&.strip).to eq(label)
    end
  end

  it "réserve les dates du calendrier aux membres" do
    match = create(:session, :jeu_libre, title: "Partie du soir")
    get infos_planning_season_path
    expect(response.body).not_to include(match.title)
    sign_in create(:user)
    get infos_planning_season_path
    expect(response.body).to include(match.title, "Ouvrir le planning complet")
  end
end

RSpec.describe "Accès au club", type: :request do
  it "ne propose à un compte en attente aucun lien réservé aux comptes actifs" do
    sign_in create(:user, activated_at: nil)
    get profile_path(tab: "season")
    expect(response).to have_http_status(:ok)
    hrefs = response.parsed_body.css("a").map { |link| link["href"].to_s }
    expect(hrefs.grep(%r{\A/(performances|me/sessions|sessions)})).to be_empty
  end

  it "reprend le panier après connexion" do
    get shop_cart_path
    post user_session_path, params: { user: { email: create(:user).email, password: "password123" } }
    expect(response).to redirect_to(shop_cart_path)
  end

  it "ouvre l'app installée sur Mon terrain" do
    get "/manifest.json"
    expect(response.parsed_body["start_url"]).to eq(home_path)
  end

  it "donne un accès direct à la connexion et ramène le visiteur à l'accueil" do
    get root_path
    expect(response.parsed_body.at_css('a[href="/users/sign_in"]')).to be_present
    get new_user_session_path
    expect(response.parsed_body.at_css("header a")["href"]).to eq(root_path)
  end

  it "donne au responsable financier sa page de gestion" do
    manager = create(:user, :financial_manager)
    post user_session_path, params: { user: { email: manager.email, password: "password123" } }
    expect(response).to redirect_to(admin_root_path)
  end

  it "affiche une licence disponible et protège les commandes groupées" do
    sign_in create(:user, activated_at: nil)
    create(:pack, :licence)
    create(:shop_campaign)
    get packs_path
    expect(response.body).to include("Prends ta licence")
    expect(response.body).not_to include("Commande groupée d'équipements ouverte")
  end
end

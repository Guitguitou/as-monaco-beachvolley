require "rails_helper"

RSpec.describe "Titres d'onglet", type: :request do
  def title = response.parsed_body.at_css("title").text

  it "donne un titre propre à chaque page et un accès direct au contenu" do
    match = create(:session, :jeu_libre, title: "Jeu d'hiver & co")
    get root_path
    expect(title).to eq("Beach-volley à Monaco - AS Monaco Beach Volley")
    get new_user_session_path
    expect(title).to eq("Connexion - AS Monaco Beach Volley")

    sign_in create(:user, :admin)
    { sessions_path => "Calendrier", session_path(match) => "Jeu d'hiver & co", admin_users_path => "Joueurs" }.each do |path, heading|
      get path
      expect(title).to start_with("#{heading} - ")
      expect(response.parsed_body.at_css('a[href="#contenu"]')).to be_present
      expect(response.parsed_body.css("main#contenu").size).to eq(1)
    end
  end
end

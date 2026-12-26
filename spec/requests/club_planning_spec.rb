require "rails_helper"

RSpec.describe "Planning de Mon terrain", type: :request do
  let(:player) { create(:user) }
  let(:start) { 2.days.from_now.change(hour: 18) }
  let!(:match) { create(:session, :jeu_libre, start_at: start, end_at: start + 90.minutes) }

  before { sign_in player }

  it "charge le jour choisi sans recharger le reste du tableau de bord" do
    get home_path(date: start.to_date), headers: { "Turbo-Frame" => "club-planning" }
    expect(response).to have_http_status(:ok)
    frame = response.parsed_body.at_css("turbo-frame#club-planning")
    expect(frame.at_css('[aria-current="date"]').text).to include(start.day.to_s)
    expect(frame.at_css(".club-match")["href"]).to eq(session_path(match, date: start.to_date, view: "calendar"))
    expect(response.body).not_to include("club-cover")
  end

  it "ignore les séances annulées" do
    match.update_column(:cancelled_at, Time.current)
    get home_path(date: start.to_date)
    expect(response.parsed_body.at_css("#club-planning").text).to include("Aucune session")
  end

  it "revient à aujourd'hui pour une date invalide" do
    get home_path(date: "2026-02-31")
    expect(response.parsed_body.at_css('[aria-current="date"]')["href"]).to eq(home_path(date: Date.current))
  end
end

RSpec.describe "Accès au planning", type: :request do
  it "renvoie un gestionnaire financier sans accès aux séances vers la gestion" do
    sign_in create(:user, :financial_manager)
    get home_path
    expect(response).to redirect_to(admin_root_path)
  end
end

# frozen_string_literal: true

require "rails_helper"

RSpec.describe MissingPlayersComponent, type: :component do
  let(:match) { create(:session, :jeu_libre, title: "Jeu du soir", max_players: 6) }

  def render_with(count, session: match)
    render_inline(described_class.new(session: session, confirmed_count: count, url: "https://club.test/sessions/1"))
  end

  it "annonce le nombre exact et prépare le message" do
    render_with(4)

    expect(page).to have_text("Il manque 2 joueurs")
    message = CGI.unescape(page.find("a")["href"])
    expect(message).to include("Il manque 2 joueurs", "Jeu du soir", match.terrain.name, "https://club.test/sessions/1")
  end

  it "se tait quand la session est complète, annulée ou passée" do
    render_with(6)
    expect(page).to have_no_css("section")

    render_with(2, session: match.tap { |session| session.cancelled_at = Time.current })
    expect(page).to have_no_css("section")
  end
end

# frozen_string_literal: true

require "rails_helper"

RSpec.describe RemovePlayerButtonComponent, type: :component do
  let(:player) { build_stubbed(:user, first_name: "Léa", last_name: "Durand") }

  it "retire le joueur après confirmation" do
    render_inline(described_class.new(player: player, url: "/sessions/1/registration", confirm: "Retirer Léa Durand ?"))

    expect(page).to have_css("form[action='/sessions/1/registration'][data-turbo-confirm='Retirer Léa Durand ?']")
    expect(page).to have_css("input[name='_method'][value='delete']", visible: :all)
    expect(page).to have_css("button[aria-label='Retirer Léa Durand']")
  end

  it "laisse la main à un dialogue sans adresse" do
    render_inline(described_class.new(player: player, data: { action: "dialog#open" }))

    expect(page).to have_no_css("form")
    expect(page).to have_css("button[type='button'][data-action='dialog#open'][aria-label='Retirer Léa Durand']")
  end
end

# frozen_string_literal: true

require "rails_helper"

RSpec.describe WaitlistQueueComponent, type: :component do
  it "situe le joueur et confirme que son solde suffit" do
    render_inline(described_class.new(position: 3, size: 4, cost: 400, missing: 0))

    expect(page).to have_text("2 joueurs avant toi")
    expect(page).to have_text("Ton solde suffit : 400 crédits")
  end

  it "ne promet rien sur le solde quand il est trop court" do
    render_inline(described_class.new(position: 1, size: 1, cost: 400, missing: 100))

    expect(page).to have_text("Tu es le prochain")
    expect(page).to have_no_text("Ton solde suffit")
  end
end

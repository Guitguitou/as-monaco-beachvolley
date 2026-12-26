# frozen_string_literal: true

require "rails_helper"

RSpec.describe EntryTicketComponent, type: :component do
  before { ClubSetting.current.update!(membership_form_url: "https://forms.example.com/adhesion") }

  it "demande d'abord la licence" do
    render_inline(described_class.new(user: build(:user, activated_at: nil, dossier_complet: false)))

    expect(page.find('[aria-current="step"]')).to have_text("Prends ta licence")
    expect(page).to have_no_link(href: "https://forms.example.com/adhesion")
  end

  it "oriente vers le club quand aucune licence n'est en vente" do
    render_inline(described_class.new(user: build(:user, activated_at: nil), licence_available: false))

    expect(page).to have_link("Contacter le club")
    expect(page).to have_no_text("Prends ta licence")
  end

  it "demande ensuite le dossier, avec le lien du formulaire" do
    render_inline(described_class.new(user: build(:user, dossier_complet: false)))

    expect(page.find('[aria-current="step"]')).to have_text("En attente de ton dossier")
    expect(page).to have_link(href: "https://forms.example.com/adhesion")
  end

  it "disparaît une fois le compte actif" do
    render_inline(described_class.new(user: build(:user, dossier_complet: true)))

    expect(page).to have_no_css("section")
  end
end

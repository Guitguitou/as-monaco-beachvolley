# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Messages de validation en français" do
  # Un champ sans traduction s'affiche en anglais (« Starts on doit être rempli »).
  it "nomme chaque champ validé" do
    Rails.application.eager_load!
    models = ApplicationRecord.descendants.reject { |model| model.abstract_class? || model.name.nil? }
    missing = models.flat_map do |model|
      attributes = model.validators.grep(ActiveModel::EachValidator).flat_map(&:attributes).uniq
      attributes.reject { |attribute| translated?(model, attribute) }.map { |attribute| "#{model.name}##{attribute}" }
    end

    expect(missing).to be_empty, missing.join(" ")
  end

  it "forme des phrases lisibles" do
    session = Session.new(max_players: 2)
    session.validate
    annonce = Annonce.new(min_players: 0)
    annonce.validate

    expect(session.errors.full_messages).to include("Titre doit être rempli")
    expect(annonce.errors.full_messages).to include("Titre doit être rempli", "Nombre de joueurs visé doit être supérieur ou égal à 1")
    expect(session.errors.full_messages.join).not_to match(/translation missing/i)
  end

  def translated?(model, attribute)
    model.lookup_ancestors.any? { |klass| I18n.exists?("activerecord.attributes.#{klass.model_name.i18n_key}.#{attribute}") } ||
      I18n.exists?("attributes.#{attribute}")
  end
end

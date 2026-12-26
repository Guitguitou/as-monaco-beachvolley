# frozen_string_literal: true

require 'rails_helper'

RSpec.describe "Admin::Dashboard", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:financial_manager) { create(:user, :financial_manager) }

  describe "GET /admin" do
    it "ne propose au responsable financier aucun lien qui lui est fermé" do
      create(:session, start_at: 2.days.from_now, end_at: 2.days.from_now + 1.hour)
      login_as(financial_manager, scope: :user)

      get admin_root_path

      expect(response.body).to include("Séances à risque")
      expect(response.body).not_to include("/admin/users", "/admin/sessions")
      get admin_sessions_path
      expect(response).to redirect_to(admin_root_path)
    end

    context "when user is admin" do
      before do
        login_as(admin, scope: :user)
      end

      it "returns http success" do
        get admin_root_path
        expect(response).to have_http_status(:success)
      end

      it "shows overview tab by default" do
        get admin_root_path
        expect(response).to have_http_status(:success)
      end

      it "affiche la fréquentation de la saison choisie" do
        get admin_root_path, params: { tab: "attendance", saison: Season.current.previous.starts_on.year }
        expect(response).to have_http_status(:success)
        expect(response.body).to include("Saison #{Season.current.previous.label}", "attendance-chart")
      end

      it "no longer has a finances tab, moved to its own page" do
        get admin_root_path, params: { tab: 'finances' }
        expect(assigns(:active_tab)).to eq("overview")
      end

      it "affiche les revenus" do
        get admin_root_path, params: { tab: "revenue" }
        expect(response).to have_http_status(:success)
      end

      it "shows coaches tab" do
        get admin_root_path, params: { tab: 'coaches' }
        expect(response).to have_http_status(:success)
      end

      it "shows alerts tab" do
        get admin_root_path, params: { tab: 'alerts' }
        expect(response).to have_http_status(:success)
      end

      it "falls back to the overview for an unknown tab" do
        get admin_root_path, params: { tab: "inconnu" }
        expect(response).to have_http_status(:success)
        expect(assigns(:active_tab)).to eq("overview")
      end
    end

    context "when user is financial manager" do
      before do
        login_as(financial_manager, scope: :user)
      end

      it "returns http success" do
        get admin_root_path
        expect(response).to have_http_status(:success)
      end
    end

    context "when user is not admin or financial manager" do
      let(:regular_user) { create(:user, activated_at: Time.current) }

      before do
        login_as(regular_user, scope: :user)
      end

      it "redirects with alert" do
        get admin_root_path
        expect(response).to have_http_status(:redirect)
        expect(flash[:alert]).to include("Accès non autorisé")
      end
    end

    context "when user is not authenticated" do
      it "redirects to sign in" do
        get admin_root_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end

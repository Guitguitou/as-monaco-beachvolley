require 'rails_helper'

RSpec.describe "Admin::Users update", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:user) { create(:user) }

  it "refuse qu'un joueur se promeuve admin via sa propre fiche" do
    login_as user, scope: :user
    patch admin_user_path(user), params: { user: { admin: "1" } }
    expect(response).to redirect_to(root_path)
    expect(user.reload.admin?).to be(false)
  end

  it 'updates user without requiring password when left blank' do
    login_as admin, scope: :user
    patch admin_user_path(user), params: { user: { first_name: 'Jane', password: '', password_confirmation: '' } }
    expect(response).to redirect_to(admin_user_path(user))
    expect(user.reload.first_name).to eq('Jane')
  end

  it 'adjusts credits via manual_adjustment' do
    login_as admin, scope: :user
    post adjust_credits_admin_user_path(user), params: { adjustment: { amount: 500 } }
    expect(response).to redirect_to(admin_user_path(user))
    expect(user.reload.balance.amount).to eq(500)
  end

  it 'coche le dossier complet depuis la fiche joueur' do
    user.update!(dossier_complet: false)
    login_as admin, scope: :user
    patch admin_user_path(user), params: { user: { dossier_complet: '1' } }
    expect(user.reload.dossier_complet).to be(true)
  end
end

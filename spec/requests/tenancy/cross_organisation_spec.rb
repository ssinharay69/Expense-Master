# rubocop:disable all

require 'rails_helper'

# M1 "done when": an admin of organisation A can't see or touch organisation B's
# data, even with a correct id. B's rows live in B's schema, and A's requests are
# switched into A's schema by ApplicationController#switch_tenant.
RSpec.describe Admin::DashboardsController, type: :controller do
  let(:admin_a) { create(:user, organization: test_organization, is_admin?: true) }

  # Organisation B with one pending expense; returns that expense's id.
  let!(:b_expense_id) do
    org_b = create(:organization)
    Apartment::Tenant.switch(org_b.subdomain) do
      create(:expense, user: create(:user, organization: org_b), notes: 'B only').id
    end
  end

  before { session[:user_id] = admin_a.id }

  it "does not list B's expenses on A's dashboard" do
    get :index
    expect(assigns(:expenses).map(&:notes)).not_to include('B only')
  end

  it "cannot approve B's expense by id" do
    expect { put :approved, params: { id: b_expense_id } }
      .to raise_error(ActiveRecord::RecordNotFound)
  end
end

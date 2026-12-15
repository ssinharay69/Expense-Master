# rubocop:disable all

require 'rails_helper'

# Jobs must run in the schema of the organisation that enqueued them.
RSpec.describe TenantAwareJob do
  let(:job_class) do
    stub_const('RecordTenantJob', Class.new(ActiveJob::Base) do
      cattr_accessor :seen
      def perform(expense)
        self.class.seen = [Apartment::Tenant.current, expense.notes]
      end
    end)
  end

  it 'remembers the tenant at enqueue time and runs the job inside it' do
    expense = create(:expense, notes: 'Taxi to client')
    serialized = job_class.new(expense).serialize
    expect(serialized['tenant']).to eq(test_organization.subdomain)

    Apartment::Tenant.reset # like a worker process, which starts in public
    ActiveJob::Base.execute(serialized)

    expect(job_class.seen).to eq([test_organization.subdomain, 'Taxi to client'])
  end
end

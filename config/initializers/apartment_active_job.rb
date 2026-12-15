# frozen_string_literal: true

# Background jobs (including `deliver_later` mails) run outside the request, so the
# request's tenant switch is gone by then. This remembers the current tenant when a job
# is enqueued and switches back to it before the job runs.
#
# We wrap perform_now (not around_perform) because ActiveJob looks up GlobalID
# arguments such as `expense:` before perform callbacks run; that lookup must
# already happen inside the right schema.
module TenantAwareJob
  attr_accessor :tenant

  def serialize
    super.merge('tenant' => tenant || Apartment::Tenant.current)
  end

  def deserialize(job_data)
    super
    self.tenant = job_data['tenant']
  end

  def perform_now
    Apartment::Tenant.switch(tenant || Apartment::Tenant.current) { super }
  end
end

ActiveSupport.on_load(:active_job) { prepend TenantAwareJob }

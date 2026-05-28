# == Schema Information
#
# Table name: events
#
#  id         :bigint           not null, primary key
#  event_name :string           not null
#  metadata   :json
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint
#
# Indexes
#
#  index_events_on_created_at  (created_at)
#  index_events_on_event_name  (event_name)
#  index_events_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Event < ApplicationRecord
  belongs_to :user, optional: true

  validates :event_name, presence: true

  # Scopes for common queries
  scope :recent, -> { order(created_at: :desc) }
  scope :by_event, ->(event_name) { where(event_name: event_name) }
  scope :by_user, ->(user) { where(user: user) }

  # Event name constants
  PAGE_VIEW = "page_view"
  BETA_MODAL_OPENED = "beta_modal_opened"
  BETA_SIGNUP_SUBMITTED = "beta_signup_submitted"
  REGISTRATION_STARTED = "registration_started"
  REGISTRATION_COMPLETED = "registration_completed"
  QR_CODE_CLICKED = "user_link_clicked"

  # Track an event
  def self.track(event_name, user: nil, metadata: {})
    create!(
      event_name: event_name,
      user: user,
      metadata: metadata
    )
  end
end

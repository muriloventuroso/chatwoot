# == Schema Information
#
# Table name: project_task_comments
#
#  id              :bigint           not null, primary key
#  content         :text             not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  author_id       :bigint
#  project_task_id :bigint           not null
#
# Indexes
#
#  index_project_task_comments_on_author_id        (author_id)
#  index_project_task_comments_on_project_task_id  (project_task_id)
#
class ProjectTaskComment < ApplicationRecord
  belongs_to :project_task, counter_cache: :comments_count
  belongs_to :author, class_name: 'User', optional: true

  validates :content, presence: true

  after_create_commit :notify_task_participants

  scope :ordered, -> { order(:created_at) }

  # Read by Notification#message_body, like a message's sender.
  def sender
    author
  end

  def push_event_data
    { id: id, content: content, sender: author&.push_event_data }
  end

  private

  def notify_task_participants
    ([project_task.assignee, project_task.creator].compact.uniq - [author]).each do |user|
      NotificationBuilder.new(
        notification_type: 'project_task_comment', user: user, account: project_task.account,
        primary_actor: project_task, secondary_actor: self
      ).perform
    end
  end
end

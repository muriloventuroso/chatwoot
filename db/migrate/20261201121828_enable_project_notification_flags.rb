class EnableProjectNotificationFlags < ActiveRecord::Migration[7.1]
  # Project notifications ship switched on; each user can turn them off in their profile.
  FLAGS = %w[project_task_assignment project_task_comment project_task_due project_member_added]
          .flat_map { |type| ["email_#{type}", "push_#{type}"] }.freeze

  def up
    toggle_flags(true)
  end

  def down
    toggle_flags(false)
  end

  private

  def toggle_flags(value)
    NotificationSetting.find_each do |setting|
      FLAGS.each { |flag| setting.public_send("#{flag}=", value) }
      setting.save!
    end
  end
end

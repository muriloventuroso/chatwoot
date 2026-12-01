class Projects::TaskDueRemindersJob < ApplicationJob
  queue_as :scheduled_jobs

  def perform
    ProjectTask.due_reminder.includes(:assignee, :account).find_each do |task|
      NotificationBuilder.new(notification_type: 'project_task_due', user: task.assignee, account: task.account, primary_actor: task).perform
    end
  end
end

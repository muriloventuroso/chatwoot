require 'rails_helper'

RSpec.describe ProjectTaskComment do
  it 'validates presence of content' do
    comment = build(:project_task_comment, content: nil)
    expect(comment).not_to be_valid
  end

  describe 'comment notification' do
    let(:project) { create(:project) }
    let(:assignee) { create(:project_member, project: project).user }
    let(:task) { create(:project_task, project: project, assignee: assignee) }

    it 'notifies the assignee and the creator of the task' do
      comment = create(:project_task_comment, project_task: task)
      recipients = Notification.where(notification_type: 'project_task_comment', secondary_actor: comment).map(&:user)
      expect(recipients).to contain_exactly(assignee, task.creator)
    end

    it 'notifies once when the assignee created the task, and never the author' do
      own_task = create(:project_task, project: project, assignee: assignee, creator: assignee)
      comment = create(:project_task_comment, project_task: own_task, author: task.creator)
      expect(Notification.where(notification_type: 'project_task_comment', secondary_actor: comment).map(&:user)).to eq([assignee])

      reply = create(:project_task_comment, project_task: own_task, author: assignee)
      expect(Notification.where(notification_type: 'project_task_comment', secondary_actor: reply)).to be_empty
    end
  end
end

require 'rails_helper'

RSpec.describe Projects::TaskDueRemindersJob do
  let(:project) { create(:project) }
  let(:assignee) { create(:project_member, project: project).user }

  it 'reminds the assignee of each task due for a reminder' do
    task = create(:project_task, project: project, assignee: assignee, due_date: Date.current)
    create(:project_task, project: project, assignee: assignee, due_date: Date.tomorrow)

    described_class.perform_now

    expect(assignee.notifications.where(notification_type: 'project_task_due').map(&:primary_actor)).to eq([task])
  end
end

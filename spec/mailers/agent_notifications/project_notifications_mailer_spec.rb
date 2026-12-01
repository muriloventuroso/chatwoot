require 'rails_helper'

RSpec.describe AgentNotifications::ProjectNotificationsMailer do
  let(:class_instance) { described_class.new }
  let(:account) { create(:account) }
  let(:project) { create(:project, account: account, name: 'Launch') }
  let(:agent) { create(:project_member, project: project).user }
  let(:task) { create(:project_task, project: project, title: 'Write <b>docs</b>', assignee: agent, due_date: Date.current) }
  let(:task_url) { "/app/accounts/#{account.id}/projects/#{project.id}?task=#{task.id}" }

  before do
    allow(described_class).to receive(:new).and_return(class_instance)
    allow(class_instance).to receive(:smtp_config_set_or_development?).and_return(true)
  end

  describe 'project_task_assignment' do
    let(:mail) { described_class.with(account: account).project_task_assignment(task, agent, nil).deliver_now }

    it 'sends the task link to the assignee with the task title escaped' do
      expect(mail.to).to eq([agent.email])
      expect(mail.subject).to eq("#{agent.available_name}, a task has been assigned to you: Write <b>docs</b>")
      expect(mail.body.encoded).to include(task_url)
      expect(mail.body.encoded).to include('Write &lt;b&gt;docs&lt;/b&gt;')
      expect(mail.body.encoded).to include("/app/accounts/#{account.id}/profile/settings")
    end
  end

  describe 'project_task_comment' do
    let(:comment) { create(:project_task_comment, project_task: task, content: 'Looks <i>good</i>') }
    let(:mail) { described_class.with(account: account).project_task_comment(task, agent, comment).deliver_now }

    it 'quotes the escaped comment and names its author' do
      expect(mail.body.encoded).to include('Looks &lt;i&gt;good&lt;/i&gt;')
      expect(mail.body.encoded).to include(comment.author.available_name)
      expect(mail.body.encoded).to include(task_url)
    end
  end

  describe 'project_task_due' do
    it 'says the task is due today' do
      mail = described_class.with(account: account).project_task_due(task, agent, nil).deliver_now
      expect(mail.subject).to eq("#{agent.available_name}, the task Write <b>docs</b> is due today")
    end

    it 'says the task is overdue once the due date has passed' do
      task.update!(due_date: Date.yesterday)
      mail = described_class.with(account: account).project_task_due(task, agent, nil).deliver_now
      expect(mail.subject).to eq("#{agent.available_name}, the task Write <b>docs</b> is overdue")
    end
  end

  describe 'project_member_added' do
    let(:adder) { create(:user, account: account) }
    let(:mail) { described_class.with(account: account).project_member_added(project, agent, adder).deliver_now }

    it 'links the project and names who added the member' do
      expect(mail.subject).to eq("#{agent.available_name}, you were added to the project Launch")
      expect(mail.body.encoded).to include("/app/accounts/#{account.id}/projects/#{project.id}")
      expect(mail.body.encoded).to include(adder.available_name)
    end
  end
end

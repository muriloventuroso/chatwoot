require 'rails_helper'

RSpec.describe ProjectMember do
  let(:project) { create(:project) }

  it 'is valid for a user of the project account' do
    member = build(:project_member, project: project)
    expect(member).to be_valid
  end

  it 'does not allow the same user twice on a project' do
    existing = create(:project_member, project: project)
    duplicate = build(:project_member, project: project, user: existing.user)
    expect(duplicate).not_to be_valid
  end

  it 'does not allow a user from another account' do
    member = build(:project_member, project: project, user: create(:user))
    expect(member).not_to be_valid
    expect(member.errors[:user]).to be_present
  end

  describe 'membership notification' do
    it 'notifies the added user' do
      member = create(:project_member, project: project)
      expect(member.user.notifications.where(notification_type: 'project_member_added', primary_actor: project)).to exist
    end

    it 'does not notify users who add themselves' do
      user = create(:user, account: project.account)
      Current.user = user
      create(:project_member, project: project, user: user)
      expect(user.notifications).to be_empty
    ensure
      Current.reset
    end
  end
end

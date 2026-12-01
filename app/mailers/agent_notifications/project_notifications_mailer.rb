class AgentNotifications::ProjectNotificationsMailer < ApplicationMailer
  def project_task_assignment(task, agent, _assigner)
    send_task_mail(task, agent, 'project_task_assignment')
  end

  def project_task_comment(task, agent, comment)
    send_task_mail(task, agent, 'project_task_comment', actor_name: comment.author&.available_name, comment_content: comment.content)
  end

  def project_task_due(task, agent, _actor)
    send_task_mail(task, agent, task.due_date.past? ? 'project_task_overdue' : 'project_task_due', due_date: I18n.l(task.due_date))
  end

  def project_member_added(project, agent, adder)
    return unless smtp_config_set_or_development?

    @agent = agent
    @project = project
    @locals = { body_key: 'mailer.agent_notifications.project_member_added.body', actor_name: adder&.available_name }
    @action_url = "#{app_account_url(project.account_id)}/projects/#{project.id}"
    subject = I18n.t('mailer.agent_notifications.project_member_added.subject', agent_name: agent.available_name, project_name: project.name)
    send_mail_with_liquid(to: agent.email, subject: subject)
  end

  private

  def send_task_mail(task, agent, i18n_key, **locals)
    return unless smtp_config_set_or_development?

    @agent = agent
    @project = task.project
    @locals = { body_key: "mailer.agent_notifications.#{i18n_key}.body", task_title: task.title, **locals }
    @action_url = "#{app_account_url(task.account_id)}/projects/#{task.project_id}?task=#{task.id}"
    subject = I18n.t("mailer.agent_notifications.#{i18n_key}.subject", agent_name: agent.available_name, task_title: task.title)
    send_mail_with_liquid(to: agent.email, subject: subject)
  end

  def liquid_locals
    super.merge(@locals).merge(
      project_name: @project.name,
      notification_settings_url: "#{app_account_url(@project.account_id)}/profile/settings"
    )
  end
end

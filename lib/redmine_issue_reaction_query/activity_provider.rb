# frozen_string_literal: true

module RedmineIssueReactionQuery
  class ActivityProvider < Redmine::Activity::Provider
    activity_provider :reactions, class_name: 'Reaction'

    def find_events(user, options = {})
      limit = options[:limit] || 10
      offset = options[:offset] || 0

      # Only reactions on issues (not on notes/journals)
      reactions = Reaction.where(reactable_type: 'Issue')
                          .includes(:user, :reactable)
                          .order(created_at: :desc)
                          .limit(limit)
                          .offset(offset)

      reactions
    end

    # Reactions are always visible if the issue is visible
    # (we don't restrict based on reaction visibility)
    def visible?(event, user = User.current)
      issue = event.reactable
      issue.is_a?(Issue) && issue.visible?(user)
    end
  end
end

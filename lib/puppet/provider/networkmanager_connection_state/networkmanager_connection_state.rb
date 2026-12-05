# frozen_string_literal: true

# Implementation for the networkmanager_connection_state type using the Resource API.
class Puppet::Provider::NetworkmanagerConnectionState::NetworkmanagerConnectionState
  # The `get` method retrieves the current connection state of NetworkManager connection profiles.
  # It is called by Puppet to determine the "is" state of resources.
  #
  # @param context [Puppet::ResourceApi::BaseContext] The context for logging and debugging.
  # @return [Array<Hash>] An array of hashes representing the current state of connections.
  #
  def get(context)
    active_connections = list_active_connections

    list_connections.map do |connection_profile|
      {
        name: connection_profile,
        state: active_connections.include?(connection_profile) ? 'active' : 'inactive'
      }
    end
  end

  def set(context, changes)
    changes.each do |res, resource_changes|
      next if resource_changes[:is][:state].nil? # But why are we getting changes for connection profiles that don't exist?? `get` doesn't return them, so this seems odd.

      if resource_changes[:should][:state] == 'active'
        nmcli('connection', 'up', 'id', res)
      else
        nmcli('connection', 'down', 'id', res)
      end
    end
  end

  private

  def list_active_connections
    nmcli('-t', '-f', 'name', 'connection', 'show', '--active').split("\n").map(&:strip).reject(&:empty?)
  end

  # The following two methods are verbatim identical to those from the other provider.
  # Where should they go (and be shared instead)?
  def list_connections
    nmcli('-t', '-f', 'name', 'connection', 'show').split("\n").map(&:strip).reject(&:empty?)
  end

  def nmcli(*args)
    command = Puppet::Util.which('nmcli')
    raise Puppet::Error, 'Unable to find nmcli in PATH' unless command

    Puppet::Util::Execution.execute([command] + args)
  end
end

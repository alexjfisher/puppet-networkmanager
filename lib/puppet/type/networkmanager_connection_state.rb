# frozen_string_literal: true

require 'puppet/resource_api'

Puppet::ResourceApi.register_type(
  name: 'networkmanager_connection_state',

  docs: <<~EOS,
    @summary a networkmanager_connection_state type
    @example Deactivate an existing connection
      networkmanager_connection_state { 'storage':
        state => inactive,
      }

    This type controls whether a particular connection profile is currently active.
  EOS

  autorequire: {
    'networkmanager_connection' => '$name',
  },

  attributes: {
    name: {
      type: 'String',
      desc: 'The name of the NetworkManager connection profile.',
      behaviour: :namevar,
    },

    state: {
      type: 'Optional[Enum[active, inactive]]',
      desc: 'Desired runtime activation state',
    }
  },
)

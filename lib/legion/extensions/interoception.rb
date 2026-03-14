# frozen_string_literal: true

require 'securerandom'
require 'legion/extensions/interoception/version'
require 'legion/extensions/interoception/helpers/constants'
require 'legion/extensions/interoception/helpers/somatic_marker'
require 'legion/extensions/interoception/helpers/body_budget'
require 'legion/extensions/interoception/runners/interoception'
require 'legion/extensions/interoception/client'

module Legion
  module Extensions
    module Interoception
      extend Legion::Extensions::Core if Legion::Extensions.const_defined? :Core
    end
  end
end

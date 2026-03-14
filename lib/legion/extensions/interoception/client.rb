# frozen_string_literal: true

require 'legion/extensions/interoception/helpers/constants'
require 'legion/extensions/interoception/helpers/somatic_marker'
require 'legion/extensions/interoception/helpers/body_budget'
require 'legion/extensions/interoception/runners/interoception'

module Legion
  module Extensions
    module Interoception
      class Client
        include Runners::Interoception

        def initialize(body_budget: nil, **)
          @body_budget = body_budget || Helpers::BodyBudget.new
        end

        private

        attr_reader :body_budget
      end
    end
  end
end

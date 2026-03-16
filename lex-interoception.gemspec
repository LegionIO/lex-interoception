# frozen_string_literal: true

require_relative 'lib/legion/extensions/interoception/version'

Gem::Specification.new do |spec|
  spec.name          = 'lex-interoception'
  spec.version       = Legion::Extensions::Interoception::VERSION
  spec.authors       = ['Esity']
  spec.email         = ['matthewdiverson@gmail.com']

  spec.summary       = 'LEX Interoception'
  spec.description   = 'Somatic marker hypothesis for brain-modeled agentic AI — internal body-state ' \
                       'monitoring, vital signal tracking, and somatic markers that bias decisions ' \
                       'based on past outcomes associated with similar internal states.'
  spec.homepage      = 'https://github.com/LegionIO/lex-interoception'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.4'

  spec.metadata['homepage_uri']          = spec.homepage
  spec.metadata['source_code_uri']       = 'https://github.com/LegionIO/lex-interoception'
  spec.metadata['documentation_uri']     = 'https://github.com/LegionIO/lex-interoception'
  spec.metadata['changelog_uri']         = 'https://github.com/LegionIO/lex-interoception'
  spec.metadata['bug_tracker_uri']       = 'https://github.com/LegionIO/lex-interoception/issues'
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir.glob('{lib,spec}/**/*') + %w[lex-interoception.gemspec Gemfile]
  end
  spec.require_paths = ['lib']
  spec.add_development_dependency 'legion-gaia'
end

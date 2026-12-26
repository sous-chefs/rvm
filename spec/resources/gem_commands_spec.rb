# frozen_string_literal: true

require 'spec_helper'

describe 'RVM gem commands' do
  step_into :rvm_gem
  platform 'ubuntu', '22.04'

  before do
    allow_any_instance_of(RvmCookbook::RvmHelper).to receive(:gem_present?).and_return(true)
  end

  recipe do
    rvm_gem 'rake' do
      version '13.1.0'
      ruby_string '3.2.0'
      gemset 'app'
      action :remove
    end

    rvm_gem 'bundler' do
      source 'https://gems.example.org'
      options ['--bindir', '/opt/tools dir']
      action :upgrade
    end
  end

  it 'removes the specified version from the selected gemset' do
    expect(chef_run.execute('rvm_gem_remove_rake').command).to eq('/usr/local/rvm/bin/rvm 3.2.0@app do gem uninstall rake --version 13.1.0 -x -I')
  end

  it 'respects custom sources and preserves spaced arguments on upgrade' do
    expect(chef_run.execute('rvm_gem_upgrade_bundler').command).to eq('/usr/local/rvm/bin/rvm default do gem update bundler --source https://gems.example.org --bindir /opt/tools\\ dir')
  end
end

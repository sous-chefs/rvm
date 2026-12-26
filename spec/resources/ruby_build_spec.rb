# frozen_string_literal: true

require 'spec_helper'

describe 'RVM Ruby build controls' do
  step_into :rvm_ruby
  platform 'ubuntu', '22.04'

  before do
    allow_any_instance_of(RvmCookbook::RvmHelper).to receive(:ruby_installed?).and_return(false)
    allow_any_instance_of(RvmCookbook::RvmHelper).to receive(:default_ruby).and_return(nil)
    allow_any_instance_of(RvmCookbook::RvmHelper).to receive(:user_home).and_return('/home/fixture')
  end

  context 'user build' do
    recipe do
      rvm_ruby 'ruby-3.2.0' do
        user 'fixture'
        patch '/opt/app fix.patch'
        install_args ['--disable-binary', '--with-openssl-dir=/opt/local ssl']
        build_environment 'MAKEFLAGS' => '-j2', 'HOME' => '/wrong'
        install_timeout 7200
        install_retries 2
        install_retry_delay 30
        default true
      end
    end

    let(:build) { chef_run.execute('rvm_install_ruby_ruby-3.2.0') }

    it 'passes each build argument and patch as one shell word' do
      expect(Shellwords.split(build.command)).to eq(['/home/fixture/.rvm/bin/rvm', 'install', 'ruby-3.2.0', '--patch', '/opt/app fix.patch', '--disable-binary', '--with-openssl-dir=/opt/local ssl'])
    end

    it 'preserves the selected RVM installation and restricts build variables to installation' do
      expect(build.environment).to include('HOME' => '/home/fixture', 'MAKEFLAGS' => '-j2', 'rvm_path' => '/home/fixture/.rvm')
      expect(chef_run.execute('rvm_set_default_ruby-3.2.0').environment).not_to have_key('MAKEFLAGS')
    end

    it 'configures the timeout and retry policy for the build' do
      expect(build.timeout).to eq(7200)
      expect(build.retries).to eq(2)
      expect(build.retry_delay).to eq(30)
    end
  end

  context 'default build' do
    recipe do
      rvm_ruby '3.2.0'
    end

    it 'retains the standard system install command without retries' do
      expect(chef_run).to run_execute('rvm_install_ruby_3.2.0').with(command: '/usr/local/rvm/bin/rvm install 3.2.0', retries: 0)
    end
  end
end

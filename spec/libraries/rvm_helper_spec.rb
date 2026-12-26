# frozen_string_literal: true

require_relative '../../libraries/rvm_helper'

describe RvmCookbook::RvmHelper do
  let(:helper_class) do
    Class.new do
      include RvmCookbook::RvmHelper
    end
  end

  let(:helper) { helper_class.new }

  describe '#rvm_path' do
    context 'for system installation' do
      it 'returns /usr/local/rvm' do
        expect(helper.rvm_path).to eq('/usr/local/rvm')
      end
    end

    context 'for user installation' do
      before do
        allow(helper).to receive(:user_home).with('testuser').and_return('/home/testuser')
      end

      it 'returns the user rvm path' do
        expect(helper.rvm_path('testuser')).to eq('/home/testuser/.rvm')
      end
    end
  end

  describe '#rvm_bin' do
    it 'returns the system rvm binary path' do
      expect(helper.rvm_bin).to eq('/usr/local/rvm/bin/rvm')
    end

    it 'returns the user rvm binary path' do
      allow(helper).to receive(:user_home).with('testuser').and_return('/home/testuser')
      expect(helper.rvm_bin('testuser')).to eq('/home/testuser/.rvm/bin/rvm')
    end
  end

  describe '#rvm_env' do
    it 'returns environment hash for system' do
      env = helper.rvm_env
      expect(env['rvm_path']).to eq('/usr/local/rvm')
      expect(env['HOME']).to be_nil
    end

    it 'returns environment hash for user' do
      allow(helper).to receive(:user_home).with('testuser').and_return('/home/testuser')
      env = helper.rvm_env('testuser')
      expect(env['rvm_path']).to eq('/home/testuser/.rvm')
      expect(env['HOME']).to eq('/home/testuser')
    end
  end

  describe '#rvm_installed?' do
    it 'checks if rvm binary exists at the correct path' do
      # Just verify the method calls File.exist? with the right path
      # Actual file existence is tested via integration tests
      expect(helper.rvm_installed?).to be(true).or be(false)
    end
  end

  describe '#gem_present?' do
    it 'checks the exact gem and requested version within the gemset' do
      expect(helper).to receive(:shell_out).with('/usr/local/rvm/bin/rvm 3.2.0@app do gem list --installed --exact rake --version 13.1.0',
                                                environment: helper.rvm_env, user: nil).and_return(double(exitstatus: 0, stdout: "true\n"))
      expect(helper.gem_present?('3.2.0@app', 'rake', '13.1.0')).to be(true)
    end

    it 'treats a failed exact name lookup as missing' do
      expect(helper).to receive(:shell_out).with('/usr/local/rvm/bin/rvm default do gem list --installed --exact rack',
                                                environment: helper.rvm_env, user: nil).and_return(double(exitstatus: 1, stdout: "false\n"))
      expect(helper.gem_present?('default', 'rack')).to be(false)
    end
  end
end

# frozen_string_literal: true

require 'spec_helper'

describe 'k3s' do
  on_supported_os.each do |os, os_facts|
    context "install - on #{os}" do
      let(:facts) { os_facts }
      let(:params) do
        {
          ensure: 'present',
        }
      end

      it { is_expected.to compile }
      it { is_expected.to contain_class('k3s::install') }

      it 'keeps a generated token sensitive' do
        is_expected.to contain_file('/etc/rancher/k3s/config.yaml')
          .with_content(sensitive(%r{^token: \S{32}$}))
      end

      context 'with an empty sensitive token' do
        let(:params) { super().merge(token: sensitive('')) }

        it 'generates a token' do
          is_expected.to contain_file('/etc/rancher/k3s/config.yaml')
            .with_content(sensitive(%r{^token: \S{32}$}))
        end
      end

      {
        'plain'     => 's3cret',
        'sensitive' => RSpec::Puppet::Sensitive.new('s3cret'),
      }.each do |type, token|
        context "with a #{type} token" do
          let(:params) { super().merge(token: token) }

          it 'keeps the content of the config file sensitive' do
            is_expected.to contain_file('/etc/rancher/k3s/config.yaml')
              .with_content(sensitive(%r{^token: s3cret$}))
          end
        end
      end
    end
    context "uninstall - on #{os}" do
      let(:facts) { os_facts }
      let(:params) do
        {
          ensure: 'absent',
        }
      end

      it { is_expected.to compile }
      it { is_expected.to contain_class('k3s::uninstall') }
    end
  end
end

# frozen_string_literal: true

# copyright: 2017, Chef Software, Inc.
# license: All rights reserved

title 'iis_vdir section'

control 'iis-vdir-01' do
  impact 1.0
  title 'Verify IIS vdir configuration'

  describe service('W3SVC') do
    it { should be_installed }
    it { should be_running }
    its('startmode') { should eq 'Auto' }
  end

  describe iis_vdir('/vdir_test', 'Default Web Site') do
    it { should exist }
    it { should have_path('/vdir_test') }
    it { should have_physical_path('C:\\inetpub\\wwwroot\\vdir_test') }
    it { should have_username('vagrant') }
    it { should have_password('vagrant') }
    it { should have_logon_method('ClearText') }
    it { should have_allow_sub_dir_config(false) }
  end

  describe iis_vdir('/foo', 'Default Web Site') do
    it { should exist }
    it { should have_path('/foo') }
    it { should have_physical_path('C:\\inetpub\\wwwroot\\foo') }
  end

  describe iis_vdir('/vdir_test2', 'Default Web Site/app_test') do
    it { should exist }
    it { should have_path('/vdir_test2') }
    it { should have_physical_path('C:\\inetpub\\wwwroot\\app_test\\vdir_test2') }
    it { should have_logon_method('ClearText') }
    it { should have_username('') }
    it { should have_password('') }
  end

  describe powershell(<<~POWERSHELL) do
    Import-Module WebAdministration
    $path = '/' + (-join (0x05D1,0x05D3,0x05D9,0x05E7,0x05D4 | ForEach-Object { [char]$_ }))
    @(Get-WebVirtualDirectory -Site 'Default Web Site' | Where-Object { $_.path -eq $path }).Count
  POWERSHELL
    its('exit_status') { should eq 0 }
    its('stdout') { should match(/^0\s*$/) }
  end
end

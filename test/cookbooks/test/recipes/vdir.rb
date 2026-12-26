# frozen_string_literal: true

#
# Cookbook:: test
# Recipe:: vdir
#
# copyright: 2017, Chef Software, Inc.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

include_recipe 'test::base_install'

docroot = IISCookbook::Constants.iis_docroot

directory docroot do
  recursive true
end

directory "#{docroot}\\vdir_test" do
  recursive true
end

directory "#{docroot}\\foo" do
  recursive true
end

directory "#{docroot}\\app_test" do
  recursive true
end

directory "#{docroot}\\app_test\\vdir_test2" do
  recursive true
end

iis_site 'Default Web Site' do
  protocol :http
  port 80
  path docroot
  action [:config, :start]
end

iis_app 'Default Web Site' do
  path '/app_test'
  application_pool 'DefaultAppPool'
  physical_path "#{docroot}\\app_test"
  enabled_protocols 'http,net.pipe'
  action [:add, :config]
end

iis_vdir 'Default Web Site/' do
  path '/vdir_test'
  physical_path "#{docroot}\\vdir_test"
  username 'vagrant'
  password 'vagrant'
  logon_method :ClearText
  allow_sub_dir_config false
  action [:add, :config]
end

iis_vdir 'Creating vDir /foo for Sitename' do
  application_name 'Default Web Site'
  path '/foo'
  physical_path "#{docroot}\\foo"
  action [:add, :config]
end

iis_vdir 'Creating vDir /vdir_test2 in app' do
  application_name 'Default Web Site/app_test'
  path '/vdir_test2'
  physical_path "#{docroot}\\app_test\\vdir_test2"
  action [:add, :config]
end

iis_vdir 'Default Web Site/' do
  path '/vdir_test'
  physical_path "#{docroot}\\vdir_test"
  username 'vagrant'
  password 'vagrant'
  logon_method :ClearText
  allow_sub_dir_config false
  action [:add, :config]
end

iis_vdir 'Create Hebrew virtual directory' do
  application_name 'Default Web Site'
  path '/בדיקה'
  physical_path docroot
end

ruby_block 'Unexpected second creation of Hebrew virtual directory' do
  block { raise 'An existing Hebrew virtual directory was added again' }
  action :nothing
end

iis_vdir 'Converge existing Hebrew virtual directory' do
  application_name 'Default Web Site'
  path '/בדיקה'
  physical_path docroot
  notifies :run, 'ruby_block[Unexpected second creation of Hebrew virtual directory]', :immediately
end

iis_vdir 'Delete Hebrew virtual directory' do
  application_name 'Default Web Site'
  path '/בדיקה'
  action :delete
end

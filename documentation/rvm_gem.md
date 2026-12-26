# rvm_gem

Manages a gem inside an RVM Ruby and optional gemset.

## Actions

| Action     | Description                |
| ---------- | -------------------------- |
| `:install` | Installs the gem (default) |
| `:remove`  | Removes the gem            |
| `:upgrade` | Updates the gem            |

## Properties

| Property       | Type          | Default       | Description                                            |
| -------------- | ------------- | ------------- | ------------------------------------------------------ |
| `package_name` | String        | Name property | Gem name                                               |
| `version`      | String        | `nil`         | Gem version to install or remove                       |
| `ruby_string`  | String        | `'default'`   | RVM Ruby to use                                        |
| `gemset`       | String        | `nil`         | Gemset to install into                                 |
| `source`       | String        | `nil`         | Custom gem source                                      |
| `options`      | String, Array | `nil`         | Additional command options                             |
| `user`         | String        | `nil`         | User RVM installation to manage; system RVM when unset |

The resource checks the exact gem name in the selected Ruby and gemset. Installation and removal also check the requested version. Upgrades check for any installed version and use the same custom source as installation.

Pass `options` as an array to preserve individual arguments, including spaces. Existing strings are passed through as shell fragments and should contain only trusted values.

## Examples

```ruby
rvm_gem 'bundler' do
  ruby_string 'ruby-3.2.0'
  options ['--bindir', '/opt/app tools']
end
```

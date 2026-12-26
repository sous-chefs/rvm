# rvm_ruby

Installs or removes a Ruby version from an RVM installation.

## Actions

| Action       | Description                         |
| ------------ | ----------------------------------- |
| `:install`   | Installs the Ruby version (default) |
| `:uninstall` | Removes the Ruby version            |

## Properties

| Property      | Type    | Default       | Description                                            |
| ------------- | ------- | ------------- | ------------------------------------------------------ |
| `ruby_string` | String  | Name property | Ruby version to install                                |
| `default`     | Boolean | `false`       | Set this Ruby as the default alias                     |
| `patch`       | String  | `nil`         | Patch argument passed to `rvm install`                 |
| `user`        | String  | `nil`         | User RVM installation to manage; system RVM when unset |

## Build controls

These settings apply only to `rvm install`. They do not affect the default alias or uninstallation. Changes to them leave an already installed Ruby in place.

* `install_args` accepts an array of strings, one argument per entry. The default is an empty array.
* `build_environment` accepts a hash of build variables. RVM's environment takes precedence for keys it sets, including the selected user's home directory.
* `install_timeout` sets the maximum seconds per attempt to a positive integer.
* `install_retries` sets the number of additional attempts to a non-negative integer.
* `install_retry_delay` sets the seconds between attempts to a non-negative integer.

Omit timeout and retry settings to keep Chef's execute defaults.

## Examples

```ruby
rvm_ruby 'ruby-3.2.0' do
  default true
  install_args ['--disable-binary']
  build_environment 'MAKEFLAGS' => '-j2'
  install_timeout 7200
  install_retries 2
  install_retry_delay 30
end
```

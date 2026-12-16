# ABOUTME: $/'s ($INPUT_RECORD_SEPARATOR's) metaobject: the separator readline and chomp use, held
# ABOUTME: by the runtime (as errno is $!'s); read and stored through Chalk::Native, the C functor.
use 5.42.0;
use utf8;

package Chalk::Impl::INPUT_RECORD_SEPARATOR;

sub new ($class) { return bless {}, $class }

sub FETCH ($self) { return Chalk::Native::input_record_separator() }

sub STORE ($self, $value) { Chalk::Native::set_input_record_separator($value); return }

1;

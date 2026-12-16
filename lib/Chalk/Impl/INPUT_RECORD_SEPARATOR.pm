# ABOUTME: $/'s ($INPUT_RECORD_SEPARATOR's) metaobject: the separator readline and chomp use, held
# ABOUTME: by the runtime (as errno is $!'s); read and stored through Chalk::Native, the C functor.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Impl::INPUT_RECORD_SEPARATOR {
    method FETCH () { return Chalk::Native::input_record_separator() }

    method STORE ($value) { Chalk::Native::set_input_record_separator($value); return }
}

1;

# ABOUTME: $$'s ($PROCESS_ID's) metaobject: the process id, asked of the system (Chalk::Native::getpid), until
# ABOUTME: the program stores another -- perl's $$ then holds that; compiled in by chalk, not a tie.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Impl::PROCESS_ID {
    field $stored;
    field $is_stored = false;   # (a store of undef is a store)

    method FETCH () { return $is_stored ? $stored : Chalk::Native::getpid() }

    method STORE ($value) { $stored = $value; $is_stored = true; return }
}

1;

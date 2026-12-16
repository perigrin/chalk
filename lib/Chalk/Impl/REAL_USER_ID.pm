# ABOUTME: $<'s ($REAL_USER_ID's) metaobject: getuid, asked each time; a store is setreuid(uid, -1),
# ABOUTME: whose failure perl ignores (errno, $!, says it) -- compiled in by chalk, not a tie.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Impl::REAL_USER_ID {
    method FETCH () { return Chalk::Native::getuid() }

    method STORE ($value) { Chalk::Native::setreuid( $value, -1 ); return }
}

1;

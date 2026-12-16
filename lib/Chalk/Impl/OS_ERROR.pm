# ABOUTME: $!'s ($OS_ERROR's) metaobject: errno -- read, its message ('' for none); stored, errno
# ABOUTME: itself. Through Chalk::Native, the C functor; compiled in by chalk, not a tie.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

# shortcut: FETCH answers the message only; perl's $! is a dualvar (the
# number too). The builder refuses $! read other than as a string until the
# dualvar type is chalk's (docs/plans/2026-12-16, decision 4).
class Chalk::Impl::OS_ERROR {
    method FETCH () { return Chalk::Native::errno_message() }

    method STORE ($value) { Chalk::Native::set_errno($value); return }
}

1;

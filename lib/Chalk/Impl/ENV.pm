# ABOUTME: %ENV's metaobject: the process environment, read through Chalk::Native (getenv), the C
# ABOUTME: functor; compiled into a program by chalk (Chalk::Impl), not a tie.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

# shortcut: FETCH only -- the builder refuses a store, an exists and the
# keys of %ENV by name; STORE (setenv), EXISTS and the iteration come with
# the wire's %ENV writes.
class Chalk::Impl::ENV {
    method FETCH ($key) { return Chalk::Native::getenv($key) }
}

1;

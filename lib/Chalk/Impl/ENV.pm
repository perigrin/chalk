# ABOUTME: %ENV's metaobject: the process environment, read through Chalk::Native (getenv), the C
# ABOUTME: functor; compiled into a program by chalk (Chalk::Impl), not a tie.
use 5.42.0;
use utf8;

package Chalk::Impl::ENV;

# shortcut: FETCH only -- B::SoN's read of $ENV{KEY} (EnvRead) has no memory
# version, so a store could not be ordered against it; the builder refuses
# every other use of %ENV by name until the wire orders the read.

sub new ($class) { return bless {}, $class }

sub FETCH ($self, $key) { return Chalk::Native::getenv($key) }

1;

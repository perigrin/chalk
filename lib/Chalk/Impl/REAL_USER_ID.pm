# ABOUTME: $<'s ($REAL_USER_ID's) metaobject: getuid, asked each time; a store is setreuid(uid, -1),
# ABOUTME: whose failure perl ignores (errno, $!, says it) -- compiled in by chalk, not a tie.
use 5.42.0;
use utf8;

package Chalk::Impl::REAL_USER_ID;

sub new ($class) { return bless {}, $class }

sub FETCH ($self) { return Chalk::Native::getuid() }

sub STORE ($self, $value) { Chalk::Native::setreuid( $value, -1 ); return }

1;

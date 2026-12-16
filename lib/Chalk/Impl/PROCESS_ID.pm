# ABOUTME: $$'s ($PROCESS_ID's) metaobject: the process id, asked of the system (Chalk::Native::getpid), until
# ABOUTME: the program stores another -- perl's $$ then holds that; compiled in by chalk, not a tie.
use 5.42.0;
use utf8;

package Chalk::Impl::PROCESS_ID;

sub new ($class) { return bless {}, $class }

sub FETCH ($self) { return exists $self->{stored} ? $self->{stored} : Chalk::Native::getpid() }

sub STORE ($self, $value) { $self->{stored} = $value; return }

1;

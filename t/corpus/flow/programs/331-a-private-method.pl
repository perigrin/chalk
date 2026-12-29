# a private method
use v5.44;
use experimental 'class';
class A { my method p { return [] } method q { return $self->&p } }
my $got = A->new->q;
#: $got  ArrayRef

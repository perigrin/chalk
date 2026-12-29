# a field may be given by new of a class under it
use v5.44;
use experimental 'class';
class Base { field $x :param :reader }
class Under :isa(Base) { }
my $got = Under->new(x => [])->x;
#: $got  ArrayRef

# a list put into an array through a reference
use v5.44;
my $r = [ 1, 2 ];
@$r = ( 'abc', {} );
#: $r->[0]  Str
#: $r->[1]  HashRef

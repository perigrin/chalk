# a call that may run the same match again undoes the test of a group
use v5.44;
sub other { 'b' =~ /(a)|b/ or die; return 1 }
sub f ( $s, $deep ) {
    $s =~ /(a)|b/ or return 1;
    defined $1 or return 1;
    other();
    #: $1  Str
    f( 'b', 0 ) if $deep;
    #~ $1  Str | Undef
    return 1;
}
f( 'a', 1 );

# the same match may run again by way of another sub
use v5.44;
sub outer ( $s, $deep ) {
    $s =~ /(a)|b/ or return 1;
    defined $1 or return 1;
    between() if $deep;
    #~ $1  Str | Undef
    return 1;
}
sub between { return outer( 'b', 0 ) }
outer( 'a', 1 );

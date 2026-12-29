# a group that must take part is still a Str when the same match has run again
use v5.44;
sub must ( $s, $deep ) {
    $s =~ /(a|b)/ or return 1;
    must( 'b', 0 ) if $deep;
    #: $1  Str
    return 1;
}
must( 'a', 1 );

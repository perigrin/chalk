# a test of a group holds until the next match
# runs: ab | b
use v5.44;
if ( $ARGV[0] =~ /(a)?b/ ) {
    if ( defined $1 ) {
        #: $1  Str
        $ARGV[0] =~ /(c)?/;
        #~ $1  Str | Undef
    }
}

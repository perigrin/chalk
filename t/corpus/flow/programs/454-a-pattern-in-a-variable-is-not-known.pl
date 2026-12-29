# a pattern in a variable is not known
# runs: a
use v5.44;
my $re = qr/(a)/;
if ( $ARGV[0] =~ $re ) {
    #~ $1  Str | Undef
}

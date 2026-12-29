# a group that may be passed over may be undef
# runs: ad | acd | abd | abde
use v5.44;
if ( $ARGV[0] =~ /^(a)(?:(b)|c)*(?:d(e)?)/ ) {
    #: $1  Str
    #: $2  Str | Undef
    #: $3  Str | Undef
}

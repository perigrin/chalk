# a bracket in a class or after a backslash is no group
# runs: (x
use v5.44;
if ( $ARGV[0] =~ /[(]|\((y)/ ) {
    #~ $1  Str | Undef
    #: $2  Undef
}

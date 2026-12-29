# is_bool tells a boolean from a number
# runs: | 1
use v5.44;
no warnings 'experimental::builtin';
use builtin 'is_bool';
my $x = @ARGV ? !!1 : 'abc';
if ( is_bool $x ) {
    #: $x  True
}
else {
    #: $x  Str
}

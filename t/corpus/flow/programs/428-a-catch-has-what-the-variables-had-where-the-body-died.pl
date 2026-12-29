# a catch has what the variables had where the body died
# runs: | 1
use v5.44;
use feature 'try';
my $x = 1;
try { $x = []; die "no\n" if @ARGV; $x = 'a' }
catch ($e) {
    #: $x  ArrayRef
    #: $e  Scalar
}
#: $x  Str | ArrayRef

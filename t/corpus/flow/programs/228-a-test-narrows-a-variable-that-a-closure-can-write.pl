# a test narrows a variable that a closure can write
use v5.44;
sub size ($s) { return length $s }
my $user = @ARGV ? undef : 'ann';
my $clear = sub { $user = undef; return };
if (defined $user) {
    #: $user  Str
    my $n = size('x');
    #: $user  Str
    $clear->();
    #~ $user  Str | Undef
    $user = 5;
    #: $user  Int
}

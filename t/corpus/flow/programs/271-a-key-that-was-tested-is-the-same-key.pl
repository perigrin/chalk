# a key that was tested is the same key
# runs: | 1
use v5.44;
my %h;
my $k = @ARGV ? 'a' : undef;
no warnings 'uninitialized';
$h{$k} = 'x';
if (defined $k) {
    #: $h{$k}  Str
}

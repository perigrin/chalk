# DESTROY may write where a value is dropped
# runs: | 1
use v5.44;
my $x = 1;
sub Gone::DESTROY { $x = [] }
my $o = bless {}, 'Gone';
undef $o if @ARGV;
#: $x  Int | ArrayRef

# a signal handler may write between any two operations
# runs: | 1
use v5.44;
my $x = 1;
$SIG{USR1} = sub { $x = [] };
kill USR1 => $$ if @ARGV;
#: $x  Int | ArrayRef

# exit does not go on
# runs: | 1
use v5.44;
my $x = [];
if (@ARGV) { $x = 1; exit }
#: $x  ArrayRef
if ( @ARGV > 1 ) { $x = 1; exit 2 }
#: $x  ArrayRef

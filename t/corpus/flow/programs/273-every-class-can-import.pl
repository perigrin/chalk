# every class can import
use v5.44;
package Dog { sub bark { return 1 } }
my $seen = 1;
if (Dog->can('import')) { $seen = [] }
#~ $seen  Int | ArrayRef

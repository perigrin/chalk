use strict; my @a; { local $a[5] = 1 } print scalar(@a), "\n";

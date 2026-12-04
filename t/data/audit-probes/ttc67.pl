our $j = "o"; sub sh { $j } my $t; for $j (1..3) { $t = sh(); last if $j == 2 } print "$j$t\n";

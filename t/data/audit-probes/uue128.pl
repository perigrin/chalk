my $i = 5; for $i (1..2) { } print "$i\n"; my $j; for $j (1..3) { last if $j == 2 } print defined $j ? "d" : "u", "\n"; my $k = 0; for (1..3) { $k = $_; last if $_ == 2 } print "$k\n";

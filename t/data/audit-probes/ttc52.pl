my $j = "o"; eval { for $j (1..3) { die "x\n" if $j == 2 } }; print "$j\n";

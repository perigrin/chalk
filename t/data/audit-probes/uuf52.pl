my @r; for my $i (1..3) { eval { next if $i == 2; push @r, $i }; } { no warnings; print "@r\n"; }

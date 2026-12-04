use feature 'try'; no warnings; my @r; for my $i (1..3) { try { next if $i == 2; push @r, $i } catch ($e) { } } print "@r\n";

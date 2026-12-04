my $t = 0; for my $i (1..100) { next if $i % 3; next unless $i % 2; last if $i > 50; $t += $i } print "$t\n";

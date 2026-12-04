my $c = 0; my $i = 0; while ($i < 10) { $i++; next unless $i % 2; next if $i == 5; $c += $i } continue { $c += 100 if $i == 10 } print "$c\n";

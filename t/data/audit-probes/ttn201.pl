my $r = [1]; my $s = $r; my $t = [1]; my %seen; $seen{$_}++ for $r, $s, $t; my %u = map { $_ => 1 } $r, $s, $t; print scalar(keys %seen), scalar(keys %u), $seen{$r}, $seen{$t}, "\n";

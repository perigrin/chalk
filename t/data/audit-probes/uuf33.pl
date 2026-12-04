use feature 'try'; no warnings; my @r; for my $i (1..3) { try { die "e$i\n" if $i == 2; push @r, "ok$i" } catch ($e) { chomp $e; push @r, "c$e" } } print "@r\n";

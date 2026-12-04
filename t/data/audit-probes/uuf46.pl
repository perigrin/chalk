use feature 'try'; no warnings; my $i = 0; while ($i < 3) { $i++; try { next if $i == 1; die "x\n" if $i == 2; print "t$i" } catch ($e) { print "c$i" } } print "\n";

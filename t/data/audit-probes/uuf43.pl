use feature 'try'; no warnings; my $t = ""; for my $i (1..2) { try { die "x\n" if $i == 1; $t .= $i } catch ($e) { $t .= "c" } finally { $t .= "f" } } print "$t\n";

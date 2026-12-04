use feature 'try'; no warnings; my $t = ""; for my $i (1..2) { for my $j (1..2) { try { die "x\n" if $i == $j; $t .= "$i$j" } catch ($e) { $t .= "!" } } } print "$t\n";

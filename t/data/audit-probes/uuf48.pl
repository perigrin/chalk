use feature 'defer'; no warnings; my $t = ""; for my $i (1..2) { defer { $t .= "d$i" } $t .= "b$i" } print "$t\n";

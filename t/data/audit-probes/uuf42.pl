use feature 'try'; no warnings; my $t = ""; for my $i (1..2) { try { $t .= $i } catch ($e) { $t .= "c" } finally { $t .= "f" } } print "$t\n";

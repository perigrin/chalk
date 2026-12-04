use feature 'defer'; no warnings; my $t = ""; { defer { $t .= "1" } defer { $t .= "2" } $t .= "0" } print "$t\n";

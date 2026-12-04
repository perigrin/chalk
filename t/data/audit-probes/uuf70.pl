{ no warnings; my $t = ""; for my $e ((1) x 3) { my $c = eval { $e++; 1 }; $t .= $c ? "w$e" : "ro" } print "$t\n"; }

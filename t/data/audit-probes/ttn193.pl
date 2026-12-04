sub f1 { 1 } sub f2 { 2 } my $r1 = \&f1; my $r2 = \&f1; my $r3 = \&f2; print $r1 == $r2 ? "same" : "diff", $r1 == $r3 ? "same" : "diff", \&f1 == \&f1 ? "same" : "diff", "\n";

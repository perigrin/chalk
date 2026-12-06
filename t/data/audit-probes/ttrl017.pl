{ local $/ = ","; my $s = "a,b,"; chomp $s; print "$s\n" } my $t = "x\n"; chomp $t; print "$t|\n";

my $x = 10; { my $x = 20; { my $x = $x + 1; print $x; } print $x; } print $x; for my $x (1..2) { print $x } print $x; if ((my $x = 5) > 3) { print $x } print "$x\n";

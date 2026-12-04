my $x = 10; { use integer; $x /= 4; } print "$x\n"; $x = 10; $x /= 4; print "$x\n";

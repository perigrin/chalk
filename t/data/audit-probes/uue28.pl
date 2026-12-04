my $x = 3; { $x++; redo if $x < 6; } print "$x\n";

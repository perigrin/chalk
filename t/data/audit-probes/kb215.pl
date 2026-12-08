my $x = $ENV{CHALK_NO_SUCH} // "5 apples"; no warnings; my $y = $x * 1; $x =~ s/\d+/6/; print "$y $x\n";

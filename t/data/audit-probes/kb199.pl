no warnings; my $s = $ENV{CHALK_NO_SUCH} // "3abc"; my $n = $s + 0; my $z = "abc" + 0; print "$n $z $s\n";

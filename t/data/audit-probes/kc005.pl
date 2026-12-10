my $y = $ENV{CHALK_NO_SUCH} // 0; my $r = \$y; (my $x = $y) ||= 7; (my $z = $y) //= 7; (my $w = $y) &&= 7; print "$x $z $w $y\n";

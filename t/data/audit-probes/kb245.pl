my $y = $ENV{CHALK_NO_SUCH} // 3; my $f = sub { $y }; my $x; ($x = $y) *= 4; (my $z = $y)--; print "$x $z $y ", $f->(), "\n";

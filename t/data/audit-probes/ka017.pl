my $f = 0; my @b = (1, 4, 16); $f |= $_ for @b; my $g = ($ENV{CHALK_NO_SUCH} // 2) | 8; print "$f $g ", $f | $g, "\n";

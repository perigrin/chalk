my $s = $ENV{CHALK_NO_SUCH} // "abc"; my $l = length $s; $s .= "d"; print "$l ", length($s), "\n";

my $s = $ENV{CHALK_NO_SUCH} // "Hello World"; my $t = $s; substr($t, 0, 5, "HELLO"); substr($s, -5) = "Perl!"; print "$s|$t|", substr($s, 2, 3), "\n";

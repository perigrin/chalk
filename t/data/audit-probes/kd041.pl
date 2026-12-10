my ($x, $y) = ('a', 'b'); my $c = @ARGV == 0; ($c ? $x : $y) .= 'z'; print "$x $y\n";

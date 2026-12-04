my @a = (5, 3, 8); my ($min, $max) = ($a[0], $a[0]); for (@a) { $min = $_ if $_ < $min; $max = $_ if $_ > $max } my $sum = 0; $sum += $_ for @a; printf "%d %d %d %.2f\n", $min, $max, $sum, $sum / @a;

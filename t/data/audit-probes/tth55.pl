my $s = sprintf("%-10s|%10s|%05d|%.3f|%5.1f%%|%s", "left", "right", 42, 3.14159, 99.5, join(",", 1..3)); print "$s\n", length($s), "\n";

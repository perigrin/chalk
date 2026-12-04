my $data = "l1\nl2\nl3\n"; open(my $fh, "<", \$data) or die; my $n = 0; while (my $line = <$fh>) { chomp $line; $n += length $line } close $fh; print "$n\n";

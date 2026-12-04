my $data = "a\nb\n"; open(my $fh, "<", \$data) or die; my $first = <$fh>; my @rest = <$fh>; print eof($fh) ? "eof" : "more", scalar(@rest), $first;
